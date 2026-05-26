import 'relic_data.dart';

String _p(String name) => 'assets/scp_red/$name.png';

RelicEffect e(RelicHook h, String t, int v, {String? f, int? l, bool? ib, String? c}) =>
    RelicEffect(hook:h, effectType:t, value:v, cardTypeFilter:f, limitPerTurn:l, ignoresBlock:ib??false, condition:c);

class RelicLibrary {
  // ═══════ Boss (6) ═══════
  static final fusionReactor     = RelicData(id:'r_fusion_reactor', name:'微型反应炉', rarity:Rarity.boss, description:'每回合+2能量\n代价: 每回合失去3HP', spritePath:_p('微型反应炉.png'), effects:[e(RelicHook.onRoundStart,'energy',2)], downside:e(RelicHook.onRoundStart,'heal',-3));
  static final quantumStorage    = RelicData(id:'r_quantum_storage',name:'量子存储', rarity:Rarity.boss, description:'手牌上限+2\n代价: 每回合少抽1张', spritePath:_p('量子存储.png'), effects:[e(RelicHook.onBattleStart,'hand_size',2)], downside:e(RelicHook.onBattleStart,'draw',-1));
  static final fusionUnit        = RelicData(id:'r_fusion_unit', name:'试制聚变供能单元', rarity:Rarity.boss, description:'所有牌费用-1(最低0)\n代价: 最大HP-20', spritePath:_p('试制聚变供能单元.png'), effects:[e(RelicHook.onBattleStart,'energy',1)], downside:e(RelicHook.onBattleStart,'max_hp',-20));
  static final darkStarFuel      = RelicData(id:'r_dark_star', name:'暗星燃料单元', rarity:Rarity.boss, description:'战斗开始时力量翻倍\n代价: 每回合只能出3张牌', spritePath:_p('暗星燃料单元.png'), effects:[e(RelicHook.onBattleStart,'strength',2)], downside:e(RelicHook.onBattleStart,'hand_size',-1));
  static final topSecretServer   = RelicData(id:'r_secret_server', name:'绝密服务器', rarity:Rarity.boss, description:'每回合额外抽3张\n代价: 每回合能量-1', spritePath:_p('绝密服务器.png'), effects:[e(RelicHook.onRoundStart,'draw',3)], downside:e(RelicHook.onRoundStart,'energy',-1));
  static final heroProof         = RelicData(id:'r_hero_proof', name:'勇者之证', rarity:Rarity.boss, description:'战斗开始获得10力量', spritePath:_p('勇者之证.png'), effects:[e(RelicHook.onBattleStart,'strength',10)]);

  // ═══════ Gold (18) ═══════
  static final goldBar           = RelicData(id:'r_gold_bar', name:'万足金条', rarity:Rarity.rare, description:'战斗开始获得5点力量', spritePath:_p('万足金条.png'), effects:[e(RelicHook.onBattleStart,'strength',5)]);
  static final africaHeart       = RelicData(id:'r_africa_heart', name:'非洲之心', rarity:Rarity.rare, description:'每回合开始回复3HP', spritePath:_p('非洲之心.png'), effects:[e(RelicHook.onRoundStart,'heal',3)]);
  static final luxuryWatch       = RelicData(id:'r_luxury_watch', name:'名贵机械表', rarity:Rarity.rare, description:'每回合开始额外抽1张', spritePath:_p('名贵机械表.png'), effects:[e(RelicHook.onRoundStart,'draw',1)]);
  static final goldCrown         = RelicData(id:'r_gold_crown', name:'万金泪冠', rarity:Rarity.rare, description:'击杀敌人获得2点力量', spritePath:_p('万金泪冠.png'), effects:[e(RelicHook.onEnemyKilled,'strength',2)]);
  static final dinoClaw          = RelicData(id:'r_dino_claw', name:'棘龙爪化石', rarity:Rarity.rare, description:'造成伤害时施加2层灼烧', spritePath:_p('棘龙爪化石.png'), effects:[e(RelicHook.onDealDamage,'burn',2)]);
  static final oceanTear         = RelicData(id:'r_ocean_tear', name:'海洋之泪', rarity:Rarity.rare, description:'治疗量+50%', spritePath:_p('海洋之泪.png'), effects:[e(RelicHook.onHeal,'heal',50)]);
  static final pureOriginium     = RelicData(id:'r_pure_originium', name:'至纯源石', rarity:Rarity.rare, description:'回合结束获得4点格挡', spritePath:_p('至纯源石.png'), effects:[e(RelicHook.onRoundEnd,'block',4)]);
  static final beastMech         = RelicData(id:'r_beast_mech', name:'巨兽机甲', rarity:Rarity.rare, description:'战斗开始获得3力量,最大HP+8', spritePath:_p('巨兽机甲.png'), effects:[e(RelicHook.onBattleStart,'strength',3),e(RelicHook.onBattleStart,'max_hp',8)]);
  static final worldCup          = RelicData(id:'r_world_cup', name:'烽火世界杯纪念奖杯', rarity:Rarity.rare, description:'击杀敌人抽2张牌', spritePath:_p('烽火世界杯纪念奖杯.png'), effects:[e(RelicHook.onEnemyKilled,'draw',2)]);
  static final femtoLaser        = RelicData(id:'r_femto_laser', name:'飞秒激光器', rarity:Rarity.rare, description:'每回合开始对随机敌人造成5点伤害', spritePath:_p('飞秒激光器.png'), effects:[e(RelicHook.onRoundStart,'damage',5)]);
  static final mandelUnit        = RelicData(id:'r_mandel_unit', name:'曼德尔超算单元', rarity:Rarity.rare, description:'打出技能牌时获得1能量(每回合1次)', spritePath:_p('曼德尔超算单元.png'), effects:[e(RelicHook.onCardPlayed,'energy',1,f:'skill',l:1)]);
  static final claudiusBust      = RelicData(id:'r_claudius_bust', name:'克劳迪乌斯半身像', rarity:Rarity.rare, description:'打出攻击牌时获得2格挡', spritePath:_p('克劳迪乌斯半身像.png'), effects:[e(RelicHook.onCardPlayed,'block',2,f:'attack')]);
  static final famousPorcelain   = RelicData(id:'r_porcelain', name:'名窑瓷器', rarity:Rarity.rare, description:'战斗开始获得100金币', spritePath:_p('名窑瓷器.png'), effects:[e(RelicHook.onBattleStart,'gold',100)]);
  static final goldCrocodile     = RelicData(id:'r_gold_croc', name:'黄金鳄鱼头雕像', rarity:Rarity.rare, description:'击杀敌人获得30金币', spritePath:_p('黄金鳄鱼头雕像.png'), effects:[e(RelicHook.onEnemyKilled,'gold',30)]);
  static final xuanwu            = RelicData(id:'r_xuanwu', name:'乙巳玄武', rarity:Rarity.rare, description:'受到伤害时获得3点格挡', spritePath:_p('乙巳玄武.png'), effects:[e(RelicHook.onTakeDamage,'block',3)]);
  static final ultrasonicKnife   = RelicData(id:'r_ultrasonic_knife', name:'超声波切割刀', rarity:Rarity.rare, description:'造成伤害时无视2点格挡', spritePath:_p('超声波切割刀.png'), effects:[e(RelicHook.onDealDamage,'pierce',2)]);
  static final amiyaFigure       = RelicData(id:'r_amiya', name:'手办-阿米娅（近卫）', rarity:Rarity.rare, description:'每回合开始对随机敌人施加1层易伤', spritePath:_p('手办-阿米娅（近卫）.png'), effects:[e(RelicHook.onRoundStart,'vulnerable',1)]);
  static final wuyanzhiMirror    = RelicData(id:'r_wuyanzhi', name:'吴彦祖之镜', rarity:Rarity.rare, description:'能量耗尽时下回合+1能量', spritePath:_p('吴彦祖之镜.png'), effects:[e(RelicHook.onOutOfEnergy,'energy',1)]);

  // ═══════ Blue (30) ═══════
  static final militaryDrone     = RelicData(id:'r_mil_drone', name:'军用无人机', rarity:Rarity.uncommon, description:'每回合开始对随机敌人造成3点伤害', spritePath:_p('军用无人机.png'), effects:[e(RelicHook.onRoundStart,'damage',3)]);
  static final bladeServer       = RelicData(id:'r_blade_server', name:'刀片服务器', rarity:Rarity.uncommon, description:'打出技能牌时抽1张(每回合1次)', spritePath:_p('刀片服务器.png'), effects:[e(RelicHook.onCardPlayed,'draw',1,f:'skill',l:1)]);
  static final fastDiskArray     = RelicData(id:'r_fast_disk', name:'高速磁盘阵列', rarity:Rarity.uncommon, description:'打出攻击牌时获得2格挡', spritePath:_p('高速磁盘阵列.png'), effects:[e(RelicHook.onCardPlayed,'block',2,f:'attack')]);
  static final luckyCarving      = RelicData(id:'r_lucky_carving', name:'幸运木雕', rarity:Rarity.uncommon, description:'能量耗尽时获得1能量', spritePath:_p('幸运木雕.png'), effects:[e(RelicHook.onOutOfEnergy,'energy',1)]);
  static final cloudStorage      = RelicData(id:'r_cloud_storage', name:'云存储阵列', rarity:Rarity.uncommon, description:'战斗开始额外抽2张', spritePath:_p('云存储阵列.png'), effects:[e(RelicHook.onBattleStart,'draw',2)]);
  static final laptop            = RelicData(id:'r_laptop', name:'笔记本电脑', rarity:Rarity.uncommon, description:'回合开始时若手牌为0,抽1张', spritePath:_p('笔记本电脑.png'), effects:[e(RelicHook.onRoundStart,'draw',1,c:'empty_hand')]);
  static final militaryRadio     = RelicData(id:'r_mil_radio', name:'军用电台', rarity:Rarity.uncommon, description:'每回合结束获得2格挡', spritePath:_p('军用电台.png'), effects:[e(RelicHook.onRoundEnd,'block',2)]);
  static final milInfoTerminal   = RelicData(id:'r_mil_info', name:'军用信息终端', rarity:Rarity.uncommon, description:'每回合开始对随机敌人施加1层虚弱', spritePath:_p('军用信息终端.png'), effects:[e(RelicHook.onRoundStart,'weak',1)]);
  static final portableRadar     = RelicData(id:'r_port_radar', name:'便携军用雷达', rarity:Rarity.uncommon, description:'战斗开始获得5格挡', spritePath:_p('便携军用雷达.png'), effects:[e(RelicHook.onBattleStart,'block',5)]);
  static final milControlTerm    = RelicData(id:'r_mil_ctrl', name:'军用控制终端', rarity:Rarity.uncommon, description:'打出攻击牌时额外造成2点伤害', spritePath:_p('军用控制终端.png'), effects:[e(RelicHook.onCardPlayed,'damage',2,f:'attack')]);
  static final milShell          = RelicData(id:'r_mil_shell', name:'军用炮弹', rarity:Rarity.uncommon, description:'造成伤害时+2伤害', spritePath:_p('军用炮弹.png'), effects:[e(RelicHook.onDealDamage,'damage',2)]);
  static final tankModel         = RelicData(id:'r_tank_model', name:'主战坦克模型', rarity:Rarity.uncommon, description:'战斗开始获得8格挡', spritePath:_p('主战坦克模型.png'), effects:[e(RelicHook.onBattleStart,'block',8)]);
  static final ifvModel          = RelicData(id:'r_ifv_model', name:'步战车模型', rarity:Rarity.uncommon, description:'受到伤害时获得2格挡', spritePath:_p('步战车模型.png'), effects:[e(RelicHook.onTakeDamage,'block',2)]);
  static final rocketFuel        = RelicData(id:'r_rocket_fuel', name:'火箭燃料', rarity:Rarity.uncommon, description:'前3回合每回合+1力量', spritePath:_p('火箭燃料.png'), effects:[e(RelicHook.onRoundStart,'strength',1,c:'early_turns')]);
  static final gasTank           = RelicData(id:'r_gas_tank', name:'高能瓦斯罐', rarity:Rarity.uncommon, description:'每回合开始回复2HP', spritePath:_p('高能瓦斯罐.png'), effects:[e(RelicHook.onRoundStart,'heal',2)]);
  static final carbonFiber       = RelicData(id:'r_carbon_fiber', name:'强化碳纤维板', rarity:Rarity.uncommon, description:'最大HP+8', spritePath:_p('强化碳纤维板.png'), effects:[e(RelicHook.onBattleStart,'max_hp',8)]);
  static final batteryPack       = RelicData(id:'r_battery_pack', name:'动力电池组', rarity:Rarity.uncommon, description:'战斗开始获得2力量', spritePath:_p('动力电池组.png'), effects:[e(RelicHook.onBattleStart,'strength',2)]);
  static final vehicleBattery    = RelicData(id:'r_veh_battery', name:'装甲车电池', rarity:Rarity.uncommon, description:'最大能量+1', spritePath:_p('装甲车电池.png'), effects:[e(RelicHook.onBattleStart,'max_energy',1)]);
  static final gpu               = RelicData(id:'r_gpu', name:'显卡', rarity:Rarity.uncommon, description:'打出攻击牌时额外造成1点伤害', spritePath:_p('显卡.png'), effects:[e(RelicHook.onCardPlayed,'damage',1,f:'attack')]);
  static final camera            = RelicData(id:'r_camera', name:'摄影机', rarity:Rarity.uncommon, description:'每回合开始对随机敌人施加1层易伤', spritePath:_p('摄影机.png'), effects:[e(RelicHook.onRoundStart,'vulnerable',1)]);
  static final locator           = RelicData(id:'r_locator', name:'定位接收器', rarity:Rarity.uncommon, description:'击杀敌人时抽1张牌', spritePath:_p('定位接收器.png'), effects:[e(RelicHook.onEnemyKilled,'draw',1)]);
  static final dataKey           = RelicData(id:'r_data_key', name:'数据密钥', rarity:Rarity.uncommon, description:'回合开始如无格挡,获得3格挡', spritePath:_p('数据密钥.png'), effects:[e(RelicHook.onRoundStart,'block',3,c:'no_block')]);
  static final blankStorage      = RelicData(id:'r_blank_storage', name:'空白存储', rarity:Rarity.uncommon, description:'出牌时对随机敌人造成2点伤害', spritePath:_p('空白存储.png'), effects:[e(RelicHook.onCardPlayed,'damage',2)]);
  static final experimentData    = RelicData(id:'r_exp_data', name:'实验数据', rarity:Rarity.uncommon, description:'打出技能牌时获得1格挡', spritePath:_p('实验数据.png'), effects:[e(RelicHook.onCardPlayed,'block',1,f:'skill')]);
  static final flightRecorder    = RelicData(id:'r_flight_rec', name:'飞行记录仪', rarity:Rarity.uncommon, description:'受到4点以上伤害时获得2格挡', spritePath:_p('飞行记录仪.png'), effects:[e(RelicHook.onTakeDamage,'block',2)]);
  static final rangefinder       = RelicData(id:'r_rangefinder', name:'测距仪', rarity:Rarity.uncommon, description:'造成伤害时+1伤害', spritePath:_p('测距仪.png'), effects:[e(RelicHook.onDealDamage,'damage',1)]);
  static final starSensor        = RelicData(id:'r_star_sensor', name:'恒星敏感器', rarity:Rarity.uncommon, description:'HP低于50%时回合开始回复3HP', spritePath:_p('恒星敏感器.png'), effects:[e(RelicHook.onRoundStart,'heal',3,c:'low_hp')]);
  static final satAntenna        = RelicData(id:'r_sat_antenna', name:'G.T.I卫星通信天线', rarity:Rarity.uncommon, description:'回合结束获得1格挡并抽1张', spritePath:_p('G.T.I卫星通信天线.png'), effects:[e(RelicHook.onRoundEnd,'block',1),e(RelicHook.onRoundEnd,'draw',1)]);
  static final robotVacuum       = RelicData(id:'r_robot_vac', name:'扫拖一体机器人', rarity:Rarity.uncommon, description:'每回合结束回复1HP', spritePath:_p('扫拖一体机器人.png'), effects:[e(RelicHook.onRoundEnd,'heal',1)]);
  static final superVacuum       = RelicData(id:'r_super_vac', name:'强力吸尘器', rarity:Rarity.uncommon, description:'每回合开始对所有敌人造成1点伤害', spritePath:_p('强力吸尘器.png'), effects:[e(RelicHook.onRoundStart,'damage',1)]);

  // ═══════ White (50) - 紧凑列表 + 工厂 ═══════
  static final _whiteDefs = [
    // name, effectType, value, hook, [condition]
    ['浮力补偿设备','block',3,'onBattleStart'],
    ['马上转运','block',2,'onBattleStart'],
    ['马上起飞','energy',1,'onBattleStart'],
    ['便携式生命支持系统','max_hp',4,'onBattleStart'],
    ['ECMO','heal',3,'onBattleStart'],
    ['呼吸机','max_hp',3,'onBattleStart'],
    ['复苏呼吸机','heal',1,'onTakeDamage'],
    ['自动体外除颤器','heal',4,'onTakeDamage'],
    ['医疗机械人','heal',1,'onRoundEnd'],
    ['高级咖啡豆','energy',1,'onRoundStart','early_turns'],
    ['奥莉薇娅香槟','heal',5,'onBattleStart'],
    ['"钻石"鱼子酱','max_hp',5,'onBattleStart'],
    ['"雷明顿"打字机','block',1,'onCardPlayed',null,'skill'],
    ['雷斯的留声机','block',1,'onRoundStart'],
    ['已封存音源','draw',1,'onBattleStart'],
    ['赛伊德的怀表','block',1,'onRoundStart'],
    ['渡鸦的录音数据-1','strength',1,'onBattleStart'],
    ['Alpha脑机实验数据-渡鸦','block',1,'onCardPlayed',null,'skill'],
    ['滑膛枪展品','strength',1,'onBattleStart'],
    ['印象派名画','gold',30,'onBattleStart'],
    ['阿萨拉极品平安果','heal',5,'onBattleStart'],
    ['黄金鸟蛋','strength',1,'onBattleStart'],
    ['黄金鸟窝','block',2,'onBattleStart'],
    ['黄金瞪羚','strength',1,'onBattleStart'],
    ['鎏金卡牌','block',2,'onBattleStart'],
    ['电子脚镣','weak',1,'onRoundStart'],
    ['潮汐监狱地图-4','draw',1,'onBattleStart'],
    ['红鲤王','heal',3,'onBattleStart'],
    ['肯小桶','block',1,'onGainBlock'],
    ['马上起飞冗余','draw',1,'onBattleStart'],
    ['手弩赤小枭','damage',1,'onRoundStart'],
    ['比利狼','damage',1,'onCardPlayed',null,'attack'],
    ['六级弹','pierce',1,'onDealDamage'],
    ['炫彩乌小蛋','block',2,'onBattleStart'],
    ['炫彩克小圈','heal',2,'onBattleStart'],
    ['炫彩兰小登','strength',1,'onBattleStart'],
    ['炫彩威小龙','damage',1,'onRoundStart'],
    ['炫彩拉小宅','draw',1,'onRoundStart'],
    ['炫彩麦小蛋','block',1,'onRoundEnd'],
    ['炫彩鸟蛋','gold',15,'onBattleStart'],
    ['炫彩足球','energy',1,'onOutOfEnergy'],
    ['GTI制式勋章','strength',1,'onBattleStart'],
    ['GTI勇气勋章','block',2,'onBattleStart'],
    ['哈夫克制式勋章','max_hp',3,'onBattleStart'],
    ['哈夫克精英勋章','max_hp',5,'onBattleStart'],
    ['阿萨拉制式勋章','heal',2,'onBattleStart'],
    ['阿萨拉赤忱勋章','heal',4,'onBattleStart'],
    ['手办_劳拉_崛起','draw',1,'onBattleStart'],
    ['契约之钥','gold',25,'onBattleStart'],
    ['空白存储2','draw',1,'onCardPlayed',null,'skill'],
  ];

  static final _hookMap = {
    'onBattleStart': RelicHook.onBattleStart,
    'onRoundStart': RelicHook.onRoundStart,
    'onRoundEnd': RelicHook.onRoundEnd,
    'onCardPlayed': RelicHook.onCardPlayed,
    'onDealDamage': RelicHook.onDealDamage,
    'onTakeDamage': RelicHook.onTakeDamage,
    'onEnemyKilled': RelicHook.onEnemyKilled,
    'onGainBlock': RelicHook.onGainBlock,
    'onHeal': RelicHook.onHeal,
    'onOutOfEnergy': RelicHook.onOutOfEnergy,
  };

  static List<RelicData> get _builtWhite {
    List<RelicData> result = [];
    for (int i = 0; i < _whiteDefs.length; i++) {
      final d = _whiteDefs[i];
      String name = d[0] as String; String eType = d[1] as String; int val = int.parse(d[2].toString());
      RelicHook hook = _hookMap[d[3]]!;
      String? cond = d.length > 4 && d[4] != null ? d[4] as String? : null;
      String? filter = d.length > 5 && d[5] != null ? d[5] as String? : null;
      String fname = name;
      // map names that differ from file names
      if (name == '"钻石"鱼子酱') fname = '"钻石"鱼子酱';
      if (name == '"雷明顿"打字机') fname = '"雷明顿"打字机';
      if (name == '空白存储2') fname = '空白存储';
      if (name == '马上起飞冗余') fname = '马上起飞';
      result.add(RelicData(
        id: 'r_white_$i', name: name, rarity: Rarity.common,
        description: _desc(eType, val, cond, filter),
        spritePath: _p('$fname.png'),
        effects: [RelicEffect(hook:hook, effectType:eType, value:val, cardTypeFilter:filter, condition:cond)],
      ));
    }
    return result;
  }

  static String _desc(String t, int v, String? c, String? f) {
    String base;
    switch (t) {
      case 'block': base = '获得$v点格挡'; break;
      case 'heal': base = '回复${v}HP'; break;
      case 'strength': base = '获得$v点力量'; break;
      case 'energy': base = '获得$v点能量'; break;
      case 'draw': base = '抽$v张牌'; break;
      case 'damage': base = '造成$v点伤害'; break;
      case 'max_hp': base = '最大HP+$v'; break;
      case 'gold': base = '获得${v}金币'; break;
      case 'weak': base = '施加$v层虚弱'; break;
      case 'pierce': base = '无视$v点格挡'; break;
      default: base = '$t +$v';
    }
    String hookDesc;
    switch (c) {
      case 'early_turns': hookDesc = '前3回合开始时'; break;
      case 'low_hp': hookDesc = 'HP低于50%时触发'; break;
      case 'no_block': hookDesc = '无格挡时触发'; break;
      default: hookDesc = '';
    }
    if (f == 'attack') hookDesc = '打出攻击牌时';
    if (f == 'skill') hookDesc = '打出技能牌时';
    if (hookDesc.isNotEmpty) return '$hookDesc$base';
    return base;
  }

  // ═══════ 分类池 ═══════
  static List<RelicData> get bossPool => [fusionReactor, quantumStorage, fusionUnit, darkStarFuel, topSecretServer, heroProof];
  static List<RelicData> get rarePool => [goldBar, africaHeart, luxuryWatch, goldCrown, dinoClaw, oceanTear, pureOriginium, beastMech, worldCup, femtoLaser, mandelUnit, claudiusBust, famousPorcelain, goldCrocodile, xuanwu, ultrasonicKnife, amiyaFigure, wuyanzhiMirror];
  static List<RelicData> get uncommonPool => [militaryDrone, bladeServer, fastDiskArray, luckyCarving, cloudStorage, laptop, militaryRadio, milInfoTerminal, portableRadar, milControlTerm, milShell, tankModel, ifvModel, rocketFuel, gasTank, carbonFiber, batteryPack, vehicleBattery, gpu, camera, locator, dataKey, blankStorage, experimentData, flightRecorder, rangefinder, starSensor, satAntenna, robotVacuum, superVacuum];
  static List<RelicData> get commonPool => _builtWhite;
  static List<RelicData> get allRelics => [...bossPool, ...rarePool, ...uncommonPool, ...commonPool];
}
