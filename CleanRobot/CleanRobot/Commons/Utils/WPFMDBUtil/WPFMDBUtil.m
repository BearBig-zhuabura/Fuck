//
//  WPFMDBUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import "WPFMDBUtil.h"
#import "CRDeviceModel.h"
#import "CRConsumablesModel.h"
#import "CRAccessoriesModel.h"
#import "CRTaskModel.h"
#import <FMDB/FMDatabase.h>
#import <FMDB/FMDatabaseQueue.h>
#import <FMDB/FMResultSet.h>
#import <UIKit/UIKit.h>

// 数据库当前版本（新增字段/表时升级此版本号）
static NSInteger const kCurrentDBVersion = 1;
// 版本表名
static NSString *const kDBVersionTableName = @"cb_db_version";

// 表名常量
static NSString *const kDeviceTableName = @"t_bluetooth_device";
static NSString *const kConsumablesTableName = @"t_consumables";
static NSString *const kAccessoriesTableName = @"t_accessories";
static NSString *const kTaskTableName = @"t_task";

@interface WPFMDBUtil ()
{
    NSString *_unbindDeviceId; ///解绑设备id
}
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
        [manager setupAppStateObserver];
    });
    return manager;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _latestDeviceDatas = [NSMutableDictionary dictionary];
        _unbindDeviceId = @"";
    }
    return self;
}

#pragma mark - 数据库初始化（包含版本检查+升级）
- (void)initDatabase
{
    // 数据库文件路径（Documents目录，防止被系统清理）
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *dbPath = [docPath stringByAppendingPathComponent:@"CleanRobot.db"];
    WPLog(@"数据库地址---->%@",dbPath);
    // 创建线程安全的数据库队列
    self.dbQueue = [FMDatabaseQueue databaseQueueWithPath:dbPath];
    
    // 初始化版本表
    [self initDBVersionTable];
    
    // 检查并升级数据库
    [self checkAndUpgradeDB];
    
    // 创建所有业务表
    [self createDeviceTableIfNeeded];
    [self createConsumablesTableIfNeeded];
    [self createAccessoriesTableIfNeeded];
    [self createTaskTableIfNeeded];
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
    
    // 获取当前数据库版本
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT version FROM %@ LIMIT 1", kDBVersionTableName]];
        if ([rs next]) {
            currentDBVersion = [rs intForColumn:@"version"];
        }
        [rs close];
    }];
    
    // 如果当前版本低于目标版本，执行升级
    if (currentDBVersion >= kCurrentDBVersion) {
        WPLog(@"数据库已是最新版本：%ld", (long)kCurrentDBVersion);
        return;
    }
    
    WPLog(@"开始升级数据库，从版本%ld→%ld", (long)currentDBVersion, (long)kCurrentDBVersion);
    
    // 按版本号依次升级（事务保证升级原子性）
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
//         if (currentDBVersion < kCurrentDBVersion) {
//             [self upgradeDBFromV1ToV2:db rollback:rollback];
//             currentDBVersion = 2;
//         }
        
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

#pragma mark - 版本升级具体实现（示例）
/// 从版本1升级到2
//- (void)upgradeDBFromV1ToV2:(FMDatabase *)db rollback:(BOOL *)rollback
//{
//    NSString *alterSQL = [NSString stringWithFormat:@"ALTER TABLE %@ ADD COLUMN signalStrength INTEGER DEFAULT 0", kDeviceTableName];
//    BOOL success = [db executeUpdate:alterSQL];
//    if (!success) {
//        WPLog(@"升级V1→V2失败：%@", [db lastError]);
//        *rollback = YES;
//        return;
//    }
//    WPLog(@"数据库升级V1→V2成功");
//}

#pragma mark - 表创建方法
/// 创建设备表
- (void)createDeviceTableIfNeeded
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        NSString *createTableSQL = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@ ("
        "deviceId TEXT PRIMARY KEY NOT NULL,"
        "deviceName TEXT,"
        "deviceImage TEXT,"
        "deviceMacAddress TEXT,"
        "deviceSN TEXT,"
        "mqttUrl TEXT,"
        "wifiName TEXT,"
        "wifiRssi INTEGER DEFAULT 0,"
        "onlineStatus INTEGER DEFAULT 0,"
        "battery INTEGER DEFAULT 0,"
        "deviceType INTEGER DEFAULT 0,"
        "notificationFlag INTEGER DEFAULT 0,"
        "status INTEGER DEFAULT 0,"
        "mode INTEGER DEFAULT 0,"
        "cleanMode INTEGER DEFAULT 0,"
        "outletPoints TEXT DEFAULT '0,0',"
        "waitTime TEXT,"
        "runTime TEXT,"
        "runArea REAL DEFAULT 0,"
        "hardwareVersion TEXT,"
        "version TEXT,"
        "userCode TEXT,"
        "updateTime TEXT)", kDeviceTableName];
        
        BOOL success = [db executeUpdate:createTableSQL];
        if (!success) {
            WPLog(@"创建设备表失败：%@", [db lastError]);
        }
    }];
}

/// 创建耗材表
- (void)createConsumablesTableIfNeeded
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        NSString *createTableSQL = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@ ("
        "consumablesId TEXT PRIMARY KEY NOT NULL,"
        "deviceId TEXT,"
        "deviceSN TEXT,"
        "consumablesName TEXT,"
        "consumablesSN TEXT,"
        "consumablesImage TEXT,"
        "consumablesType TEXT,"
        "status INTEGER DEFAULT 0,"
        "lastReplacementTime INTEGER DEFAULT 0,"
        "component INTEGER DEFAULT 0,"
        "updateTime TEXT)", kConsumablesTableName];
        
        BOOL success = [db executeUpdate:createTableSQL];
        if (!success) {
            WPLog(@"创建耗材表失败：%@", [db lastError]);
        }
    }];
}

/// 创建配件表
- (void)createAccessoriesTableIfNeeded
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        NSString *createTableSQL = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@ ("
        "accessoriesId TEXT PRIMARY KEY NOT NULL,"
        "deviceId TEXT,"
        "deviceSN TEXT,"
        "accessoriesName TEXT,"
        "accessoriesImage TEXT,"
        "accessoriesSN TEXT,"
        "accessoriesType TEXT,"
        "status INTEGER DEFAULT 0,"
        "updateTime TEXT)", kAccessoriesTableName];
        
        BOOL success = [db executeUpdate:createTableSQL];
        if (!success) {
            WPLog(@"创建配件表失败：%@", [db lastError]);
        }
    }];
}

/// 创建任务表
- (void)createTaskTableIfNeeded
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        NSString *createTableSQL = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@ ("
        "taskId TEXT PRIMARY KEY NOT NULL,"
        "deviceName TEXT,"
        "deviceId TEXT,"
        "deviceSN TEXT,"
        "deviceMode INTEGER DEFAULT 0,"
        "deviceModeName TEXT,"
        "deviceCleanMode INTEGER DEFAULT 0,"
        "deviceCleanModeName TEXT,"
        "taskName TEXT,"
        "taskTime TEXT,"
        "taskStatus INTEGER DEFAULT 0,"
        "updateTime TEXT)", kTaskTableName];
        
        BOOL success = [db executeUpdate:createTableSQL];
        if (!success) {
            WPLog(@"创建任务表失败：%@", [db lastError]);
        }
    }];
}

#pragma mark - 定时器配置（10秒更新一次设备数据）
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

#pragma mark - 设备数据核心操作
///设备基本信息
- (void)deviceInfoToModelWithData:(NSDictionary*)data deviceId:(NSString *)deviceId
{
    
    ///刚好在解绑的时候来了一条解绑设备的基本数据，直接过滤掉
    if (WPStrIsNotEmpty(_unbindDeviceId) && [_unbindDeviceId isEqualToString:deviceId]) {
        _unbindDeviceId = @"";
        return;
    }
    
    
    CRDeviceModel *device = [self getDeviceWithId:deviceId];
    
    NSDictionary *buttonSignal = data[@"button_signal"];
    NSNumber *button_signal_value = buttonSignal[@"value"];
    
    NSNumber *notification_flag_value = data[@"notification_flag"];
    
    device.notificationFlag = [notification_flag_value integerValue];
    
    NSDictionary *wifiRssi = data[@"wifi_rssi"];
    NSNumber *wifi_rssi_value = wifiRssi[@"value"];
    
    device.wifiRssi = [wifi_rssi_value integerValue];
    
    NSDictionary *taskAndCleanMode = data[@"task_and_clean_mode"];
    NSNumber *clean_mode_value = taskAndCleanMode[@"clean_mode"];
    
    device.cleanMode = [clean_mode_value integerValue];
    
    ///设备正常在线
    if ([button_signal_value integerValue] == 0) {
        device.status = 1;
        NSDictionary *batteryInfo = data[@"battery_info"];
        NSNumber *battery_value_percent = batteryInfo[@"battery_value_percent"];
        device.battery = [battery_value_percent integerValue];
        
        
        NSDictionary *chargingStateInfo = batteryInfo[@"charging_state"];
        NSNumber *charging_state = chargingStateInfo[@"value"];
        
        if ([charging_state integerValue] == 1) {
            device.status = 5;
        }
    }else{
        device.status = 0;
    }
    device.updateTime = [NSDate currentTimes];
    
    [self recordLatestDeviceData:device];
}

/// 记录最新设备数据（仅存内存）
- (void)recordLatestDeviceData:(CRDeviceModel *)device
{
    if (!device || !device.deviceId.length) {
        WPLog(@"设备ID为空，无法记录最新数据");
        return;
    }
    
    // 加锁保证线程安全（蓝牙数据可能从子线程推送）
    @synchronized (self.latestDeviceDatas) {
        self.latestDeviceDatas[device.deviceId] = device;
    }
}

/// 立即数据库更新设备数据
- (void)manualUpdateDBDeviceData:(CRDeviceModel *)device
{
    //去掉内存中的当前设备的待存储的数据
    @synchronized (self.latestDeviceDatas) {
        [self.latestDeviceDatas removeObjectForKey:device.deviceId];
    }

    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ "
        "(deviceId, deviceName, deviceImage, deviceMacAddress, deviceSN, mqttUrl, wifiName, wifiRssi, "
        "onlineStatus, battery, deviceType, notificationFlag, status, mode, cleanMode, outletPoints, "
        "waitTime, runTime, runArea, hardwareVersion, version, userCode, updateTime) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", kDeviceTableName];

        BOOL success = [db executeUpdate:sql,
                        device.deviceId ?: @"",
                        device.deviceName ?: @"",
                        device.deviceImage ?: @"",
                        device.deviceMacAddress ?: @"",
                        device.deviceSN ?: @"",
                        device.mqttUrl ?: @"",
                        device.wifiName ?: @"",
                        @(device.wifiRssi),
                        @(device.onlineStatus),
                        @(device.battery),
                        @(device.deviceType),
                        @(device.notificationFlag),
                        @(device.status),
                        @(device.mode),
                        @(device.cleanMode),
                        device.outletPoints ?: @"0,0",
                        device.waitTime ?: @"",
                        device.runTime ?: @"",
                        @(device.runArea),
                        device.hardwareVersion ?: @"",
                        device.version ?: @"",
                        device.userCode ?: @"",
                        device.updateTime ?: [NSDate currentTimes]];

        if (!success) {
            WPLog(@"更新设备[%@]失败：%@", device.deviceId, [db lastError]);
            *rollback = YES;
        } else {
            WPLog(@"更新设备[%@]事务执行成功", device.deviceId);
        }
    }];
}

/// 把内存中最新设备数据更新到数据库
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
        NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ ("
        "deviceId, deviceName, deviceImage, deviceMacAddress, deviceSN, mqttUrl, wifiName, wifiRssi,"
        "onlineStatus, battery, deviceType, notificationFlag, status, mode, cleanMode, outletPoints,"
        "waitTime, runTime, runArea, hardwareVersion, version, userCode, updateTime) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", kDeviceTableName];
        
        for (CRDeviceModel *device in tempDatas.allValues) {
            ///如果是解绑的设备的一条数据，那么不存
            if ([_unbindDeviceId isEqualToString:device.deviceId]) {
                _unbindDeviceId = @"";
                break;
            }
            NSDictionary *dict = [device toDictionary];
            BOOL success = [db executeUpdate:sql,
                            dict[@"deviceId"],
                            dict[@"deviceName"],
                            dict[@"deviceImage"],
                            dict[@"deviceMacAddress"],
                            dict[@"deviceSN"],
                            dict[@"mqttUrl"],
                            dict[@"wifiName"],
                            dict[@"wifiRssi"],
                            dict[@"onlineStatus"],
                            dict[@"battery"],
                            dict[@"deviceType"],
                            dict[@"notificationFlag"],
                            dict[@"status"],
                            dict[@"mode"],
                            dict[@"cleanMode"],
                            dict[@"outletPoints"],
                            dict[@"waitTime"],
                            dict[@"runTime"],
                            dict[@"runArea"],
                            dict[@"hardwareVersion"],
                            dict[@"version"],
                            dict[@"userCode"],
                            dict[@"updateTime"]];
            
            if (!success) {
                WPLog(@"更新设备[%@]失败：%@", device.deviceId, [db lastError]);
                *rollback = YES; // 事务回滚
                break;
            }
        }
    }];
}

/// 手动触发设备数据更新
- (void)manualUpdateDeviceToDB
{
    [self updateLatestDatasToDB];
}

/// 获取所有已存储的设备列表
- (NSArray<CRDeviceModel *> *)getAllDevices
{
    NSMutableArray *devices = [NSMutableArray array];
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@", kDeviceTableName]];
        while ([rs next]) {
            CRDeviceModel *device = [[CRDeviceModel alloc] init];
            device.deviceName = [rs stringForColumn:@"deviceName"];
            device.deviceImage = [rs stringForColumn:@"deviceImage"];
            device.deviceMacAddress = [rs stringForColumn:@"deviceMacAddress"];
            device.deviceSN = [rs stringForColumn:@"deviceSN"];
            device.deviceId = [rs stringForColumn:@"deviceId"];
            device.mqttUrl = [rs stringForColumn:@"mqttUrl"];
            device.wifiName = [rs stringForColumn:@"wifiName"];
            device.wifiRssi = [rs intForColumn:@"wifiRssi"];
            device.onlineStatus = [rs intForColumn:@"onlineStatus"];
            device.battery = [rs intForColumn:@"battery"];
            device.deviceType = [rs intForColumn:@"deviceType"];
            device.notificationFlag = [rs intForColumn:@"notificationFlag"];
            device.status = [rs intForColumn:@"status"];
            device.mode = [rs intForColumn:@"mode"];
            device.cleanMode = [rs intForColumn:@"cleanMode"];
            device.outletPoints = [rs stringForColumn:@"outletPoints"];
            device.waitTime = [rs stringForColumn:@"waitTime"];
            device.runTime = [rs stringForColumn:@"runTime"];
            device.runArea = [rs doubleForColumn:@"runArea"];
            device.hardwareVersion = [rs stringForColumn:@"hardwareVersion"];
            device.version = [rs stringForColumn:@"version"];
            device.userCode = [rs stringForColumn:@"userCode"];
            device.updateTime = [rs stringForColumn:@"updateTime"];
            
            // 关键：如果内存里有最新数据，覆盖数据库读取的旧值
            @synchronized (self.latestDeviceDatas) {
                CRDeviceModel *latestDevice = self.latestDeviceDatas[device.deviceId];
                if (latestDevice) {
                    device.mode = latestDevice.mode;
                    device.cleanMode = latestDevice.cleanMode;
                    // 其他需要实时更新的字段也可以在这里覆盖
                }
            }
            
            [devices addObject:device];
        }
        [rs close];
    }];
    
    return devices;
}

/// 根据Id获取单个设备
- (CRDeviceModel *)getDeviceWithId:(NSString *)Id
{
    if (!Id.length) return nil;
    
    __block CRDeviceModel *device = nil;
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@ WHERE deviceId = ?", kDeviceTableName], Id];
        if ([rs next]) {
            device = [[CRDeviceModel alloc] init];
            device.deviceName = [rs stringForColumn:@"deviceName"];
            device.deviceImage = [rs stringForColumn:@"deviceImage"];
            device.deviceMacAddress = [rs stringForColumn:@"deviceMacAddress"];
            device.deviceSN = [rs stringForColumn:@"deviceSN"];
            device.deviceId = [rs stringForColumn:@"deviceId"];
            device.mqttUrl = [rs stringForColumn:@"mqttUrl"];
            device.wifiName = [rs stringForColumn:@"wifiName"];
            device.wifiRssi = [rs intForColumn:@"wifiRssi"];
            device.onlineStatus = [rs intForColumn:@"onlineStatus"];
            device.battery = [rs intForColumn:@"battery"];
            device.deviceType = [rs intForColumn:@"deviceType"];
            device.notificationFlag = [rs intForColumn:@"notificationFlag"];
            device.status = [rs intForColumn:@"status"];
            device.mode = [rs intForColumn:@"mode"];
            device.cleanMode = [rs intForColumn:@"cleanMode"];
            device.outletPoints = [rs stringForColumn:@"outletPoints"];
            device.waitTime = [rs stringForColumn:@"waitTime"];
            device.runTime = [rs stringForColumn:@"runTime"];
            device.runArea = [rs doubleForColumn:@"runArea"];
            device.hardwareVersion = [rs stringForColumn:@"hardwareVersion"];
            device.version = [rs stringForColumn:@"version"];
            device.userCode = [rs stringForColumn:@"userCode"];
            device.updateTime = [rs stringForColumn:@"updateTime"];
        }
        [rs close];
    }];
    
    return device;
}

/// 删除指定Id的设备
- (void)deleteDeviceWithId:(NSString *)Id
{
    if (!Id.length) return;
    
    _unbindDeviceId = Id;
    
    //去掉内存中的当前设备的待存储的数据
    @synchronized (self.latestDeviceDatas) {
        [self.latestDeviceDatas removeObjectForKey:Id];
    }
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:[NSString stringWithFormat:@"DELETE FROM %@ WHERE deviceId = ?", kDeviceTableName], Id];
        if (!success) {
            WPLog(@"删除设备[%@]失败：%@", Id, [db lastError]);
        }
    }];
}

/// 清空所有设备数据
- (void)clearAllDevices
{
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:[NSString stringWithFormat:@"DELETE FROM %@", kDeviceTableName]];
        if (!success) {
            WPLog(@"清空设备表失败：%@", [db lastError]);
        }
    }];
}

#pragma mark - 耗材相关操作
/// 新增/更新耗材数据
- (void)saveOrUpdateConsumables:(CRConsumablesModel *)consumables
{
    if (!consumables || !consumables.consumablesSN.length) {
        WPLog(@"耗材SN为空，无法保存");
        return;
    }
    
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ ("
        "consumablesId, deviceId, deviceSN, consumablesName, consumablesSN, consumablesImage, consumablesType, status,"
        "lastReplacementTime, component, updateTime) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", kConsumablesTableName];
        
        NSDictionary *dict = [consumables toDictionary];
        BOOL success = [db executeUpdate:sql,
                        dict[@"consumablesId"],
                        dict[@"deviceId"],
                        dict[@"deviceSN"],
                        dict[@"consumablesName"],
                        dict[@"consumablesSN"],
                        dict[@"consumablesImage"],
                        dict[@"consumablesType"],
                        dict[@"status"],
                        dict[@"lastReplacementTime"],
                        dict[@"component"],
                        dict[@"updateTime"]];
        
        if (!success) {
            WPLog(@"保存耗材[%@]失败：%@", consumables.consumablesSN, [db lastError]);
            *rollback = YES;
        }
    }];
}

/// 根据Id获取耗材信息
- (CRConsumablesModel *)getConsumablesWithId:(NSString *)Id
{
    if (!Id.length) return nil;
    
    __block CRConsumablesModel *model = nil;
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@ WHERE consumablesId = ?", kConsumablesTableName], Id];
        if ([rs next]) {
            model = [[CRConsumablesModel alloc] init];
            model.consumablesName = [rs stringForColumn:@"consumablesName"];
            model.consumablesImage = [rs stringForColumn:@"consumablesImage"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.consumablesId = [rs stringForColumn:@"consumablesId"];
            model.consumablesSN = [rs stringForColumn:@"consumablesSN"];
            model.consumablesType = [rs stringForColumn:@"consumablesType"];
            model.status = [rs intForColumn:@"status"];
            model.lastReplacementTime = [rs intForColumn:@"lastReplacementTime"];
            model.component = [rs intForColumn:@"component"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
        }
        [rs close];
    }];
    
    return model;
}

/// 获取所有耗材列表
- (NSArray<CRConsumablesModel *> *)getAllConsumables
{
    NSMutableArray *list = [NSMutableArray array];
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@", kConsumablesTableName]];
        while ([rs next]) {
            CRConsumablesModel *model = [[CRConsumablesModel alloc] init];
            model.consumablesName = [rs stringForColumn:@"consumablesName"];
            model.consumablesImage = [rs stringForColumn:@"consumablesImage"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.consumablesId = [rs stringForColumn:@"consumablesId"];
            model.consumablesSN = [rs stringForColumn:@"consumablesSN"];
            model.consumablesType = [rs stringForColumn:@"consumablesType"];
            model.status = [rs intForColumn:@"status"];
            model.lastReplacementTime = [rs intForColumn:@"lastReplacementTime"];
            model.component = [rs intForColumn:@"component"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
            
            [list addObject:model];
        }
        [rs close];
    }];
    
    return list;
}

/// 删除指定Id的耗材
- (void)deleteConsumablesWithId:(NSString *)Id
{
    if (!Id.length) return;
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:[NSString stringWithFormat:@"DELETE FROM %@ WHERE consumablesId = ?", kConsumablesTableName], Id];
        if (!success) {
            WPLog(@"删除耗材[%@]失败：%@", Id, [db lastError]);
        }
    }];
}

#pragma mark - 配件相关操作
/// 新增/更新配件数据
- (void)saveOrUpdateAccessories:(CRAccessoriesModel *)accessories
{
    if (!accessories || !accessories.accessoriesSN.length) {
        WPLog(@"配件SN为空，无法保存");
        return;
    }
    
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ ("
        "accessoriesId, deviceId, deviceSN, accessoriesName, accessoriesImage, accessoriesSN, accessoriesType, status, updateTime) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)", kAccessoriesTableName];
        
        NSDictionary *dict = [accessories toDictionary];
        BOOL success = [db executeUpdate:sql,
                        dict[@"accessoriesId"],
                        dict[@"deviceId"],
                        dict[@"deviceSN"],
                        dict[@"accessoriesName"],
                        dict[@"accessoriesImage"],
                        dict[@"accessoriesSN"],
                        dict[@"accessoriesType"],
                        dict[@"status"],
                        dict[@"updateTime"]];
        
        if (!success) {
            WPLog(@"保存配件[%@]失败：%@", accessories.accessoriesSN, [db lastError]);
            *rollback = YES;
        }
    }];
}

/// 根据Id获取配件信息
- (CRAccessoriesModel *)getAccessoriesWithId:(NSString *)Id
{
    if (!Id.length) return nil;
    
    __block CRAccessoriesModel *model = nil;
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@ WHERE accessoriesId = ?", kAccessoriesTableName], Id];
        if ([rs next]) {
            model = [[CRAccessoriesModel alloc] init];
            model.accessoriesName = [rs stringForColumn:@"accessoriesName"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.accessoriesImage = [rs stringForColumn:@"accessoriesImage"];
            model.accessoriesId = [rs stringForColumn:@"accessoriesId"];
            model.accessoriesSN = [rs stringForColumn:@"accessoriesSN"];
            model.accessoriesType = [rs stringForColumn:@"accessoriesType"];
            model.status = [rs intForColumn:@"status"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
        }
        [rs close];
    }];
    
    return model;
}

/// 获取所有配件列表
- (NSArray<CRAccessoriesModel *> *)getAllAccessories
{
    NSMutableArray *list = [NSMutableArray array];
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@", kAccessoriesTableName]];
        while ([rs next]) {
            CRAccessoriesModel *model = [[CRAccessoriesModel alloc] init];
            model.accessoriesName = [rs stringForColumn:@"accessoriesName"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.accessoriesImage = [rs stringForColumn:@"accessoriesImage"];
            model.accessoriesId = [rs stringForColumn:@"accessoriesId"];
            model.accessoriesSN = [rs stringForColumn:@"accessoriesSN"];
            model.accessoriesType = [rs stringForColumn:@"accessoriesType"];
            model.status = [rs intForColumn:@"status"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
            
            [list addObject:model];
        }
        [rs close];
    }];
    
    return list;
}

/// 删除指定Id的配件
- (void)deleteAccessoriesWithId:(NSString *)Id
{
    if (!Id.length) return;
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:[NSString stringWithFormat:@"DELETE FROM %@ WHERE accessoriesId = ?", kAccessoriesTableName], Id];
        if (!success) {
            WPLog(@"删除配件[%@]失败：%@", Id, [db lastError]);
        }
    }];
}

#pragma mark - 任务相关操作
/// 新增/更新任务数据
- (void)saveOrUpdateTask:(CRTaskModel *)task
{
    if (!task || !task.taskId.length) {
        WPLog(@"任务ID为空，无法保存");
        return;
    }
    
    [self.dbQueue inTransaction:^(FMDatabase *db, BOOL *rollback) {
        NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ ("
        "taskId, deviceName, deviceId, deviceSN, deviceMode, deviceModeName,"
        "deviceCleanMode, deviceCleanModeName, taskName, taskTime, taskStatus, updateTime) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", kTaskTableName];
        
        NSDictionary *dict = [task toDictionary];
        BOOL success = [db executeUpdate:sql,
                        dict[@"taskId"],
                        dict[@"deviceName"],
                        dict[@"deviceId"],
                        dict[@"deviceSN"],
                        dict[@"deviceMode"],
                        dict[@"deviceModeName"],
                        dict[@"deviceCleanMode"],
                        dict[@"deviceCleanModeName"],
                        dict[@"taskName"],
                        dict[@"taskTime"],
                        dict[@"taskStatus"],
                        dict[@"updateTime"]];
        
        if (!success) {
            WPLog(@"保存任务[%@]失败：%@", task.taskId, [db lastError]);
            *rollback = YES;
        }
    }];
}

/// 根据任务ID获取任务信息
- (CRTaskModel *)getTaskWithTaskId:(NSString *)taskId
{
    if (!taskId.length) return nil;
    
    __block CRTaskModel *model = nil;
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@ WHERE taskId = ?", kTaskTableName], taskId];
        if ([rs next]) {
            model = [[CRTaskModel alloc] init];
            model.deviceName = [rs stringForColumn:@"deviceName"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.deviceMode = [rs intForColumn:@"deviceMode"];
            model.deviceModeName = [rs stringForColumn:@"deviceModeName"];
            model.deviceCleanMode = [rs intForColumn:@"deviceCleanMode"];
            model.deviceCleanModeName = [rs stringForColumn:@"deviceCleanModeName"];
            model.taskName = [rs stringForColumn:@"taskName"];
            model.taskId = [rs stringForColumn:@"taskId"];
            model.taskTime = [rs stringForColumn:@"taskTime"];
            model.taskStatus = [rs intForColumn:@"taskStatus"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
        }
        [rs close];
    }];
    
    return model;
}

/// 根据设备Id获取任务列表
- (NSArray<CRTaskModel *> *)getTasksWithDeviceId:(NSString *)Id
{
    if (!Id.length) return @[];
    
    NSMutableArray *list = [NSMutableArray array];
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@ WHERE deviceId = ?", kTaskTableName], Id];
        while ([rs next]) {
            CRTaskModel *model = [[CRTaskModel alloc] init];
            model.deviceName = [rs stringForColumn:@"deviceName"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.deviceMode = [rs intForColumn:@"deviceMode"];
            model.deviceModeName = [rs stringForColumn:@"deviceModeName"];
            model.deviceCleanMode = [rs intForColumn:@"deviceCleanMode"];
            model.deviceCleanModeName = [rs stringForColumn:@"deviceCleanModeName"];
            model.taskName = [rs stringForColumn:@"taskName"];
            model.taskId = [rs stringForColumn:@"taskId"];
            model.taskTime = [rs stringForColumn:@"taskTime"];
            model.taskStatus = [rs intForColumn:@"taskStatus"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
            
            [list addObject:model];
        }
        [rs close];
    }];
    
    return list;
}

/// 获取所有任务列表
- (NSArray<CRTaskModel *> *)getAllTasks
{
    NSMutableArray *list = [NSMutableArray array];
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        FMResultSet *rs = [db executeQuery:[NSString stringWithFormat:@"SELECT * FROM %@", kTaskTableName]];
        while ([rs next]) {
            CRTaskModel *model = [[CRTaskModel alloc] init];
            model.deviceName = [rs stringForColumn:@"deviceName"];
            model.deviceId = [rs stringForColumn:@"deviceId"];
            model.deviceSN = [rs stringForColumn:@"deviceSN"];
            model.deviceMode = [rs intForColumn:@"deviceMode"];
            model.deviceModeName = [rs stringForColumn:@"deviceModeName"];
            model.deviceCleanMode = [rs intForColumn:@"deviceCleanMode"];
            model.deviceCleanModeName = [rs stringForColumn:@"deviceCleanModeName"];
            model.taskName = [rs stringForColumn:@"taskName"];
            model.taskId = [rs stringForColumn:@"taskId"];
            model.taskTime = [rs stringForColumn:@"taskTime"];
            model.taskStatus = [rs intForColumn:@"taskStatus"];
            model.updateTime = [rs stringForColumn:@"updateTime"];
            
            [list addObject:model];
        }
        [rs close];
    }];
    
    return list;
}

/// 删除指定任务ID的任务
- (void)deleteTaskWithTaskId:(NSString *)taskId
{
    if (!taskId.length) return;
    
    [self.dbQueue inDatabase:^(FMDatabase *db) {
        BOOL success = [db executeUpdate:[NSString stringWithFormat:@"DELETE FROM %@ WHERE taskId = ?", kTaskTableName], taskId];
        if (!success) {
            WPLog(@"删除任务[%@]失败：%@", taskId, [db lastError]);
        }
    }];
}

#pragma mark - App状态回调
- (void)appWillResignActive
{
    // App进入后台，触发一次设备数据更新
    [self manualUpdateDeviceToDB];
}

- (void)appWillTerminate
{
    // App即将退出，触发一次设备数据更新
    [self manualUpdateDeviceToDB];
}

#pragma mark - 销毁
- (void)dealloc
{
    [self.updateTimer invalidate];
    self.updateTimer = nil;
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
