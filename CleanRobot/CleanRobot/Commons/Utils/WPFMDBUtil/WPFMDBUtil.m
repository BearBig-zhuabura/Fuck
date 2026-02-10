//
//  WPFMDBUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import "WPFMDBUtil.h"
#import "CRDeviceModel.h"
#import <FMDB/FMDB.h>

// 数据库当前版本（新增字段时升级此版本号，如从1→2）
static NSInteger const kCurrentDBVersion = 1;
// 版本表名
static NSString *const kDBVersionTableName = @"cb_db_version";

@interface WPFMDBUtil ()

/// FMDB数据库队列（线程安全）
@property (nonatomic, strong) FMDatabaseQueue *dbQueue;
/// 内存暂存最新设备数据（key: sn，value: CRDeviceModel）
@property (nonatomic, strong) NSMutableDictionary *latestDeviceDatas;
/// 10秒更新定时器
@property (nonatomic, strong) NSTimer *updateTimer;

@end

@implementation WPFMDBUtil

+ (instancetype)sharedManager
{
    static WPFMDBUtil *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[self alloc] init];
        [manager initDatabase];
        [manager setupUpdateTimer];
        [manager setupAppStateObserver]; // 监听App状态，退出时更新
    });
    return manager;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _latestDeviceDatas = [NSMutableDictionary dictionary];
    }
    return self;
}

#pragma mark - 数据库初始化（包含版本检查+升级）
- (void)initDatabase
{
    // 数据库文件路径（Documents目录，防止被系统清理）
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *dbPath = [docPath stringByAppendingPathComponent:@"CleanRobot.db"];
    
    // 创建线程安全的数据库队列
    self.dbQueue = [FMDatabaseQueue databaseQueueWithPath:dbPath];
    
    // 1. 初始化版本表
    [self initDBVersionTable];
    
    // 2. 检查并升级数据库
    [self checkAndUpgradeDB];
    
    // 3. 创建设备表（如果是全新安装，直接创建）
    [self createDeviceTableIfNeeded];
}

#pragma mark - 版本表初始化
- (void)initDBVersionTable
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        // 创建版本表（存储当前数据库版本号）
        NSString *createVersionTableSQL = @"CREATE TABLE IF NOT EXISTS %@ ("
        "version INTEGER NOT NULL DEFAULT 0,"
        "updateTime TEXT NOT NULL)";
        createVersionTableSQL = [NSString stringWithFormat:createVersionTableSQL, kDBVersionTableName];
        
        BOOL success = [db executeUpdate:createVersionTableSQL];
        if (!success) {
            WPLog(@"创建版本表失败：%@", [db lastError]);
            return;
        }
        
        // 如果版本表无数据，插入初始版本0
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT COUNT(*) FROM %@", kDBVersionTableName]];
        if ([rs next] && [rs intForColumnIndex:0] == 0) {
            NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
            formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
            NSString *updateTime = [formatter stringFromDate:[NSDate date]];
            
            [db executeUpdate:[NSString stringWithFormat:@"INSERT INTO %@ (version, updateTime) VALUES (?, ?)", kDBVersionTableName], @0, updateTime];
        }
        [rs close];
    }];
}

#pragma mark - 检查并升级数据库
- (void)checkAndUpgradeDB
{
    __block NSInteger currentDBVersion = 0;
    
    // 1. 获取当前数据库版本
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT version FROM %@ LIMIT 1", kDBVersionTableName]];
        if ([rs next]) {
            currentDBVersion = [rs intForColumn:@"version"];
        }
        [rs close];
    }];
    
    // 2. 如果当前版本低于目标版本，执行升级
    if (currentDBVersion >= kCurrentDBVersion) {
        WPLog(@"数据库已是最新版本：%ld", (long)kCurrentDBVersion);
        return;
    }
    
    WPLog(@"开始升级数据库，从版本%ld→%ld", (long)currentDBVersion, (long)kCurrentDBVersion);
    
    // 3. 按版本号依次升级（事务保证升级原子性）
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        // 版本1→2：示例（后续新增字段时，复制此逻辑修改）
        if (currentDBVersion < 2) {
            [self upgradeDBFromV1ToV2:db rollback:rollback];
            currentDBVersion = 2;
        }
        
        // 版本2→3：如果后续再新增字段，添加此处逻辑
        // if (currentDBVersion < 3) {
        //     [self upgradeDBFromV2ToV3:db rollback:rollback];
        //     currentDBVersion = 3;
        // }
        
        // 升级完成后，更新版本号
        if (!*rollback) {
            NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
            formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
            NSString *updateTime = [formatter stringFromDate:[NSDate date]];
            
            BOOL success = [db executeUpdate:[NSString stringWithFormat:@"UPDATE %@ SET version = ?, updateTime = ?", kDBVersionTableName], @(kCurrentDBVersion), updateTime];
            if (!success) {
                WPLog(@"更新版本号失败：%@", [db lastError]);
                *rollback = YES;
            }
        }
    }];
    
    WPLog(@"数据库升级成功，当前版本：%ld", (long)kCurrentDBVersion);
}

#pragma mark - 版本升级具体实现（示例：V1→V2，新增字段）
/// 示例：从版本1升级到2（新增`signalStrength`字段：信号强度）
- (void)upgradeDBFromV1ToV2:(FMDatabase *)db rollback:(BOOL *)rollback
{
    // 1. 新增字段（添加默认值，兼容旧数据）
    NSString *alterSQL = @"ALTER TABLE t_bluetooth_device ADD COLUMN signalStrength INTEGER DEFAULT 0";
    BOOL success = [db executeUpdate:alterSQL];
    if (!success) {
        WPLog(@"升级V1→V2失败：%@", [db lastError]);
        *rollback = YES;
        return;
    }
    
    // 2. 如果需要初始化新增字段的默认值，可在此执行
    // 例如：[db executeUpdate:@"UPDATE t_bluetooth_device SET signalStrength = 0 WHERE signalStrength IS NULL"];
    
    WPLog(@"数据库升级V1→V2成功");
}

#pragma mark - 创建设备表（全新安装时）
- (void)createDeviceTableIfNeeded
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        // 注意：此处的表结构要与最新版本一致（比如V2包含signalStrength字段）
        NSString *createTableSQL = @"CREATE TABLE IF NOT EXISTS t_bluetooth_device ("
        "sn TEXT PRIMARY KEY NOT NULL,"
        "name TEXT,"
        "macAddress TEXT,"
        "did TEXT,"
        "battery INTEGER,"
        "status INTEGER,"
        "mode INTEGER,"
        "updateTime TEXT,"
        "signalStrength INTEGER DEFAULT 0)"; // V2新增字段
        
        BOOL success = [db executeUpdate:createTableSQL];
        if (!success) {
            WPLog(@"创建设备表失败：%@", [db lastError]);
        }
    }];
}

#pragma mark - 定时器配置（10秒更新一次）
- (void)setupUpdateTimer
{
    // 销毁旧定时器，避免重复
    [self.updateTimer invalidate];
    self.updateTimer = nil;
    
    // 创建10秒重复定时器（主队列，避免子线程问题）
    self.updateTimer = [NSTimer scheduledTimerWithTimeInterval:10.0
                                                        target:self
                                                      selector:@selector(updateLatestDatasToDB)
                                                      userInfo:nil
                                                       repeats:YES];
    // 添加到通用运行循环模式，保证App后台时也能执行
    [[NSRunLoop mainRunLoop] addTimer:self.updateTimer forMode:NSRunLoopCommonModes];
}

#pragma mark - 监听App状态（退出/进入后台时更新数据库）
- (void)setupAppStateObserver
{
    // 监听App进入后台/终止事件
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(appWillResignActive)
                                                 name:UIApplicationWillResignActiveNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(appWillTerminate)
                                                 name:UIApplicationWillTerminateNotification
                                               object:nil];
}

#pragma mark - 核心业务方法
/// 记录最新设备数据（蓝牙200ms推送数据时调用，仅存内存）
- (void)recordLatestDeviceData:(CRDeviceModel *)device
{
    if (!device || !device.sn.length) {
        WPLog(@"设备SN为空，无法记录最新数据");
        return;
    }
    
    // 加锁保证线程安全（蓝牙数据可能从子线程推送）
    @synchronized (self.latestDeviceDatas) {
        self.latestDeviceDatas[device.sn] = device;
    }
}

/// 把内存中最新数据更新到数据库（定时器/手动触发）
- (void)updateLatestDatasToDB
{
    // 加锁读取并清空最新数据字典，避免更新过程中新增数据
    NSMutableDictionary *tempDatas = nil;
    @synchronized (self.latestDeviceDatas) {
        tempDatas = [self.latestDeviceDatas mutableCopy];
        [self.latestDeviceDatas removeAllObjects];
    }
    
    if (tempDatas.count == 0) return;
    
    // 批量更新到数据库（事务保证效率）
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        // 注意：SQL语句要包含最新字段（比如V2的signalStrength）
        NSString *sql = @"REPLACE INTO t_bluetooth_device (sn, name, macAddress, did, battery, status, mode, updateTime, signalStrength) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        for (CRDeviceModel *device in tempDatas.allValues) {
            NSDictionary *dict = [device toDictionary];
            // 兼容新增字段，无值则传默认值0
            NSInteger signalStrength = [dict[@"signalStrength"] integerValue];
            
            BOOL success = [db executeUpdate:sql,
                            dict[@"sn"],
                            dict[@"name"],
                            dict[@"macAddress"],
                            dict[@"did"],
                            dict[@"battery"],
                            dict[@"status"],
                            dict[@"mode"],
                            dict[@"updateTime"],
                            @(signalStrength)];
            
            if (!success) {
                WPLog(@"更新设备[%@]失败：%@", device.sn, [db lastError]);
                *rollback = YES; // 事务回滚
                break;
            }
        }
    }];
}

/// 手动触发数据库更新（设备断开时调用）
- (void)manualUpdateDeviceToDB
{
    [self updateLatestDatasToDB];
}

#pragma mark - App状态回调
- (void)appWillResignActive {
    // App进入后台，触发一次数据库更新
    [self manualUpdateDeviceToDB];
}

- (void)appWillTerminate {
    // App即将退出，触发一次数据库更新
    [self manualUpdateDeviceToDB];
}

#pragma mark - 数据库查询/删除方法
- (NSArray<CRDeviceModel *> *)getAllDevices
{
    NSMutableArray *devices = [NSMutableArray array];
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        // 查询包含最新字段
        FMResultSet *rs = [db executeQuery:@"SELECT * FROM t_bluetooth_device"];
        while ([rs next]) {
            NSDictionary *dict = @{
                @"sn": [rs stringForColumn:@"sn"],
                @"name": [rs stringForColumn:@"name"],
                @"macAddress": [rs stringForColumn:@"macAddress"],
                @"did": [rs stringForColumn:@"did"],
                @"battery": @([rs intForColumn:@"battery"]),
                @"status": @([rs intForColumn:@"status"]),
                @"mode": @([rs intForColumn:@"mode"]),
                @"updateTime": [rs stringForColumn:@"updateTime"],
                @"signalStrength": @([rs intForColumn:@"signalStrength"]) // V2新增字段
            };
            CRDeviceModel *device = [CRDeviceModel deviceWithDictionary:dict];
            [devices addObject:device];
        }
        [rs close];
    }];
    
    return devices;
}

- (CRDeviceModel *)getDeviceWithSN:(NSString *)sn
{
    if (!sn.length) return nil;
    
    __block CRDeviceModel *device = nil;
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:@"SELECT * FROM t_bluetooth_device WHERE sn = ?", sn];
        if ([rs next]) {
            NSDictionary *dict = @{
                @"sn": [rs stringForColumn:@"sn"],
                @"name": [rs stringForColumn:@"name"],
                @"macAddress": [rs stringForColumn:@"macAddress"],
                @"did": [rs stringForColumn:@"did"],
                @"battery": @([rs intForColumn:@"battery"]),
                @"status": @([rs intForColumn:@"status"]),
                @"mode": @([rs intForColumn:@"mode"]),
                @"updateTime": [rs stringForColumn:@"updateTime"],
                @"signalStrength": @([rs intForColumn:@"signalStrength"]) // V2新增字段
            };
            device = [CRDeviceModel deviceWithDictionary:dict];
        }
        [rs close];
    }];
    
    return device;
}

- (void)deleteDeviceWithSN:(NSString *)sn {
    if (!sn.length) return;
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:@"DELETE FROM t_bluetooth_device WHERE sn = ?", sn];
        if (!success) {
            WPLog(@"删除设备[%@]失败：%@", sn, [db lastError]);
        }
    }];
}

- (void)clearAllDevices
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:@"DELETE FROM t_bluetooth_device"];
        if (!success) {
            WPLog(@"清空设备表失败：%@", [db lastError]);
        }
    }];
}

#pragma mark - 销毁
- (void)dealloc
{
    [self.updateTimer invalidate];
    self.updateTimer = nil;
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
