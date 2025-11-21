-- Bulk insert script for China-only landmark data
-- Generated for Supabase/PostgreSQL. Run inside Supabase SQL Editor.
-- Recommendation: TRUNCATE target tables (or run inside a transaction) before executing to avoid duplicates.

begin;

-- Regions dictionary (manual IDs for reproducibility)
insert into public.regions (id, region_name)
values
  (1, '华北'),
  (2, '华东'),
  (3, '华南'),
  (4, '华中'),
  (5, '西南'),
  (6, '西北'),
  (7, '东北')
on conflict (id) do nothing;

-- Categories dictionary (id 8 can be added later if needed)
insert into public.categories (id, category_name)
values
  (1, '历史遗址'),
  (2, '文化古迹'),
  (3, '自然风光'),
  (4, '现代地标'),
  (5, '宗教建筑'),
  (6, '古城古镇'),
  (7, '湖泊/湿地')
on conflict (id) do nothing;

-- Landmark seeds (45 records, all within Mainland China + SARs)
insert into public.landmarks
  (name, location, description, image_url, region_id, category_id, average_rating)
values
  ('故宫博物院', '北京市东城区景山前街4号', '明清皇家宫殿群，轴线对称布局与近180万件馆藏彰显大明大清工艺巅峰。', 'https://lp-cms-production.imgix.net/2025-05/shutterstock366534866.jpg?auto=format%2Ccompress&fit=crop&h=810&q=72&w=1440', 1, 1, 4.9),
  ('颐和园', '北京市海淀区新建宫门路19号', '以昆明湖、万寿山构成的皇家园林，融汇南北造园技艺，被誉“皇家园林博物馆”。', 'https://images.unsplash.com/photo-1698118300637-2d45f0d08324?fm=jpg&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3VtbWVyJTIwcGFsYWNlfGVufDB8fDB8fHww&ixlib=rb-4.1.0&q=60&w=3000', 1, 2, 4.8),
  ('天坛公园', '北京市东城区天坛路甲1号', '明清皇帝祭天祈谷之所，祈年殿与回音壁体现古代声学与木构建筑智慧。', 'https://www.pexels.com/photo/lost-temple-china-1423579/', 1, 5, 4.7),
  ('八达岭长城', '北京市延庆区军都山关沟北口', '万里长城保存最完善的一段，明代关堡、敌楼密布，是“不到长城非好汉”的象征。', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/30/03/12/e0/caption.jpg?h=-1&s=1&w=1200', 1, 1, 4.8),
  ('承德避暑山庄', '河北省承德市双桥区', '清帝夏季理政园林，拥有“平原园林”“山地园林”等多样景致与藏式寺庙群。', 'https://i.ytimg.com/vi/tXJlxhnwE8o/hq720.jpg?rs=AOn4CLCz2zD_83UYPA5j17aVq3uVnE5mHQ&sqp=-oaymwEhCK4FEIIDSFryq4qpAxMIARUAAAAAGAElAADIQj0AgKJD', 1, 2, 4.6),
  ('平遥古城', '山西省晋中市平遥县', '明代城墙与票号街区完整保留，展示晋商金融、镖局文化与北方民居形态。', 'https://img.mp.sohu.com/q_70%2Cc_zoom%2Cw_640/upload/20160524/9a88d1f0d354484cbbe9b6670df85c41_th.jpg', 1, 6, 4.7),
  ('云冈石窟', '山西省大同市云冈区武周山南麓', '始于北魏的石窟群，现存洞窟252个、造像5.1万余尊，体现佛教汉化融合。', 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/61292-Yungang-Grottoes_%2828498548881%29.jpg/330px-61292-Yungang-Grottoes_%2828498548881%29.jpg', 1, 2, 4.8),
  ('呼伦贝尔草原', '内蒙古自治区呼伦贝尔市陈巴尔虎旗', '世界三大草原之一，成群牛羊与蜿蜒莫日格勒河描绘北疆牧歌风貌。', 'https://ak-d.tripcdn.com/images/1mi0112000f5n4ka44A2B.jpg?proc=source%2Ftrip', 1, 3, 4.7),
  ('黄山风景区', '安徽省黄山市黄山区', '奇松、怪石、云海、温泉、冬雪“五绝”闻名，花岗岩山岳线条洗练。', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/18/4d/19/2f/amazing-sunset-and-clouds.jpg?h=500&s=1&w=900', 2, 3, 4.9),
  ('宏村', '安徽省黄山市黟县', '世界文化遗产村落，牛形水系与月沼、南湖构成徽派粉墙黛瓦的水墨景致。', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/17/7d/7a/e1/photo0jpg.jpg?h=1200&s=1&w=1200', 2, 6, 4.6),
  ('西湖风景名胜区', '浙江省杭州市西湖区', '以“苏堤春晓”“雷峰夕照”等十景著称，湖山园林融诗词典故。', 'https://ak-d.tripcdn.com/images/100b1f000001gsojf08C3.jpg?proc=source%2Ftrip', 2, 7, 4.8),
  ('拙政园', '江苏省苏州市姑苏区东北街178号', '江南古典园林代表，水景占地大、亭台轩榭错落，是世界文化遗产。', 'https://www.ourchinastory.com/images/cover/travel-leisure/2021/10/square/%E7%95%B6%E4%BB%A3%E4%B8%AD%E5%9C%8B-%E6%BD%AE%E9%81%8A%E7%94%9F%E6%B4%BB-%E6%97%85%E9%81%8A%E9%A2%A8%E7%89%A9-%E6%8B%99%E6%94%BF%E5%9C%92COVER_x1.jpg', 2, 2, 4.7),
  ('南浔古镇', '浙江省湖州市南浔区人瑞路', '明清时期丝商富庶之地，红房子与百间楼沿河排布，呈现江南水乡肌理。', 'https://res.klook.com/image/upload/activities/qvijhu4z7vamdemcqyud.jpg', 2, 6, 4.5),
  ('上海外滩与陆家嘴天际线', '上海市黄浦区中山东一路', '万国建筑群与东方明珠、上海中心等摩天楼交织，展现城市现代化速度。', 'https://img95.699pic.com/xsj/0r/gx/av.jpg%21/fw/700/watermark/url/L3hzai93YXRlcl9kZXRhaWwyLnBuZw/align/southeast', 2, 4, 4.7),
  ('鼓浪屿', '福建省厦门市思明区', '“万国建筑博览”小岛，钢琴与有轨电车文化浓郁，联合国教科文组织世界遗产。', 'https://ak-d.tripcdn.com/images/200w16000000zvsxaD4BB_R_960_660_R5_D.webp', 2, 6, 4.6),
  ('武夷山九曲溪', '福建省南平市武夷山市', '丹霞峰林与九曲溪竹筏组合，盛产大红袍等武夷岩茶。', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/13/3a/c8/02/caption.jpg?h=-1&s=1&w=1200', 2, 3, 4.8),
  ('泰山', '山东省泰安市', '五岳之首，十八盘登山道与岱庙、碧霞祠等庙观群形成“山城合一”。', 'https://whlyj.taian.gov.cn/picture/-1/1902251556075725146.jpg', 2, 3, 4.7),
  ('桂林漓江', '广西壮族自治区桂林市至阳朔县', '喀斯特峰林倒影江面，构成“山水甲天下”的水墨意境。', 'https://tse2.mm.bing.net/th/id/OIP.W7HFMLEu7NHFVzCXB2kSsQHaE8?w=474&h=379&c=7&p=0', 3, 3, 4.8),
  ('遇龙河竹筏漂流', '广西壮族自治区阳朔县白沙镇', '遇龙河水缓清澈，人工竹筏漂行穿梭峰林村舍，体验田园慢生活。', 'https://yangshuolvyou.com/wp-content/uploads/2013/08/yulonghe.jpg', 3, 3, 4.6),
  ('陈家祠', '广东省广州市荔湾区中山七路', '岭南祠堂建筑巅峰，木雕、灰塑、陶塑与潮绣工艺层层堆叠。', 'https://www.lw.gov.cn/img/0/920/920663/9051669.jpg', 3, 2, 4.5),
  ('大梅沙海滨公园', '广东省深圳市盐田区大梅沙', '南中国海岸线代表性沙滩，开放式湾区配合都市天际线。', 'https://cdn.hk01.com/di/media/images/dw/20250710/1020038943267098624675301.jpeg/dfB98n8yVlKWFnToStfpNAUBvOB53dsJ3gdUJN4HVCQ?v=w1280r16_9', 3, 3, 4.4),
  ('亚龙湾', '海南省三亚市吉阳区', '弧形海湾珊瑚礁海域，细腻沙滩与热带植被构成“天下第一湾”名片。', 'https://pic.ylwpark.com/image/201503/30/5518b70991785.jpg', 3, 3, 4.7),
  ('龙门石窟', '河南省洛阳市洛龙区龙门镇', '北魏至宋代开凿，保留佛龛2,300余个、造像11万余尊，石刻艺术宝库。', 'https://www.ourchinastory.com/images/cover/travel-leisure/2021/11/square/%E7%95%B6%E4%BB%A3%E4%B8%AD%E5%9C%8B-%E4%B8%AD%E5%9C%8B%E6%97%85%E9%81%8A-%E6%B2%B3%E5%8D%97%E6%97%85%E9%81%8A-%E6%B2%B3%E5%8D%97-%E9%BE%8D%E9%96%80%E7%9F%B3%E7%AA%9F-cover_x1.jpg', 4, 2, 4.8),
  ('少林寺', '河南省登封市嵩山南麓', '禅宗祖庭与少林功夫起源地，常住院、塔林展示千年禅武文化。', 'https://upload.wikimedia.org/wikipedia/commons/0/09/Shaolinsi.JPG', 4, 5, 4.6),
  ('岳麓书院', '湖南省长沙市岳麓区', '北宋创建的千年学府，藏书楼与爱晚亭承载湖湘学派精神。', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/1a/5b/5c/40/photo2jpg.jpg?h=500&s=1&w=900', 4, 2, 4.5),
  ('张家界国家森林公园', '湖南省张家界市武陵源区', '石英砂岩峰林云雾缭绕，是电影《阿凡达》悬浮山灵感来源。', 'https://res.klook.com/images/fl_lossy.progressive%2Cq_65/c_fill%2Cw_2500%2Ch_1406/w_80%2Cx_15%2Cy_15%2Cg_south_west%2Cl_Klook_water_br_trans_yhcmh3/activities/tdkfgxqm0b3usrqmtplv/%E5%BC%A0%E5%AE%B6%E7%95%8C%E5%A4%A9%E9%97%A8%E5%B1%B1%E5%9B%BD%E5%AE%B6%E6%A3%AE%E6%9E%97%E5%85%AC%E5%9B%AD1%E6%97%A5%E6%B8%B8%EF%BC%88%E5%B8%82%E5%8C%BA%E6%8E%A5%E9%80%81%2B%E4%B8%96%E7%95%8C%E6%9C%80%E9%95%BF%E7%B4%A2%E9%81%93%2B99%E9%81%93%E9%80%9A%E5%A4%A9%E5%A4%A7%E9%81%93%2B%E5%A4%A9%E9%97%A8%E6%B4%9E%2B%E7%8E%BB%E7%92%83%E6%A0%88%E9%81%93%EF%BC%89-Klook%E5%AE%A2%E8%B7%AF.jpg', 4, 3, 4.9),
  ('凤凰古城', '湖南省湘西土家族苗族自治州凤凰县', '沱江穿城而过，吊脚楼、水车与苗族、土家族文化交织。', 'https://media-cdn.tripadvisor.com/media/daodao/photo-s/01/fd/41/cd/caption.jpg', 4, 6, 4.6),
  ('武当山金顶', '湖北省十堰市丹江口市武当山镇', '明代皇家道教圣山，金殿、紫霄宫与悬崖栈道构成“仙山琼阁”。', 'https://ak-d.tripcdn.com/images/1mi2y12000ouo3das3C7C_C_400_10000_Q70.webp?proc=source%2Ftrip&proc=source%2Ftrip', 4, 5, 4.7),
  ('九寨沟', '四川省阿坝藏族羌族自治州九寨沟县', '碧水海子、钙华瀑布与雪峰森林交织，兼具自然遗产与生物多样性价值。', 'https://5b0988e595225.cdn.sohucs.com/q_70%2Cc_zoom%2Cw_640/images/20191006/23216b04866a44cf815504b520a80ed5.jpeg', 5, 7, 4.9),
  ('乐山大佛', '四川省乐山市市中区凌云路', '唐代摩崖石刻弥勒佛，高71米，与岷江、大渡河风景线相映。', 'https://imgs.699pic.com/images/501/801/474.jpg%21list1x.v2', 5, 5, 4.7),
  ('青城山', '四川省成都市都江堰市', '道教名山之一，古树清泉环抱的古建群散落在云雾密林。', 'https://q0.itc.cn/q_70/images01/20240125/519decf2195e4435a32e137e2c7cebb3.png', 5, 5, 4.6),
  ('稻城亚丁', '四川省甘孜藏族自治州稻城县', '央迈勇、仙乃日、夏诺多吉三神山与高原海子组成“蓝色星球最后的净土”。', 'https://image.greentourasia.com/profile/upload/20250123151055A142.jpg', 5, 3, 4.8),
  ('香格里拉普达措国家公园', '云南省迪庆藏族自治州香格里拉市', '碧塔海、属都湖及湿地草甸展现高原湖泊与原始森林景观。', 'https://www.ourchinastory.com/images/cover/travel-leisure/2021/09/square/%E7%95%B6%E4%BB%A3%E4%B8%AD%E5%9C%8B-%E6%BD%AE%E9%81%8A%E7%94%9F%E6%B4%BB-%E6%97%85%E9%81%8A%E9%A2%A8%E7%89%A9-%E6%99%AE%E9%81%94%E6%8E%AA%E5%9C%8B%E5%AE%B6%E5%85%AC%E5%9C%92COVER_x1.jpg', 5, 7, 4.6),
  ('丽江古城', '云南省丽江市古城区', '纳西族木府、四方街与水巷体系保存完好，被誉“东巴文化活化石”。', 'https://ak-d.tripcdn.com/images/1mi0z12000djzae1gD392_W_400_0_R5_Q90.jpg?proc=source%2Ftrip', 5, 6, 4.7),
  ('西双版纳热带雨林', '云南省西双版纳傣族自治州景洪市', '亚洲大陆唯一热带雨林自然保护区，热带植物、亚洲象栖息地密集。', 'https://p7.itc.cn/q_70/images03/20210926/bfb6b8d3457d41e7b175447c89f0b621.jpeg', 5, 3, 4.6),
  ('青海湖', '青海省海南藏族自治州共和县', '中国最大内陆咸水湖，环湖草甸与候鸟栖息地组成高原生态长廊。', 'https://images.openai.com/static-rsc-1/vTsnMVMqyp7SBanWoSCcKekqfBuJvSyRxayj_ccYO5ENPFvzeteCwtKzNc_xkHoqJGNV8Auolcj65J7rL6U0MnD-A3mId_Ud3QxysZtxtzW9ktFjpwfcpCnHfOKMHwXsg9Rzr1jXWQ9OvEozZIE40w', 6, 7, 4.6),
  ('茶卡盐湖', '青海省海西蒙古族藏族自治州乌兰县', '“天空之镜”盐湖，湖面反射雪山云朵，盐雕与轨道小火车极具特色。', 'https://www.artisan.com.tw/Zupload/004718/004864/00052442.jpg', 6, 7, 4.5),
  ('莫高窟', '甘肃省敦煌市鸣沙山东麓', '包含壁画4.5万平方米、彩塑2000余身，丝绸之路艺术宝库。', 'https://i.epochtimes.com/assets/uploads/2020/11/Mogao-Caves-No390-Sculpture-600x400.jpg', 6, 2, 4.8),
  ('张掖丹霞地貌', '甘肃省张掖市临泽县倪家营乡', '多彩砂岩地层经长期侵蚀形成彩丘沟壑，被称“上帝打翻的调色盘”。', 'https://www.ourchinastory.com/images/cover/travel-leisure/2021/11/square/%E7%95%B6%E4%BB%A3%E4%B8%AD%E5%9C%8B-%E4%B8%AD%E5%9C%8B%E6%97%85%E9%81%8A-%E7%94%98%E8%82%85%E6%97%85%E9%81%8A-%E7%94%98%E8%82%85-%E5%BC%B5%E6%8E%96-%E4%B8%83%E5%BD%A9%E4%B8%B9%E9%9C%9E-cover_x1.jpg', 6, 3, 4.7),
  ('嘉峪关长城', '甘肃省嘉峪关市', '明长城西端第一墩，关城、瓮城与防御体系完整保留。', 'https://pic.yupoo.com/fotomag/fdc2d5ba/403d5a8c.jpg', 6, 1, 4.6),
  ('喀纳斯湖', '新疆维吾尔自治区阿勒泰地区布尔津县', '高山冰川融水形成的碧色湖泊，晨雾与金秋白桦林极具层次。', 'https://www.10wallpaper.com/wallpaper/1920x1200/1604/Kanas_Lake_Xinjiang_China_Travel_Photo_HD_Wallpaper_1920x1200.jpg', 6, 7, 4.8),
  ('兵马俑（秦始皇陵博物院）', '陕西省西安市临潼区秦陵北路', '上万件陶俑实景展示秦军阵列，被誉“世界第八大奇迹”。', 'https://images.openai.com/static-rsc-1/DexhUdX2OhwR-pf247F_TVpDfMzNiiyasreHO6cGto2j3l1U4kyxJJjoO76s9bGI9GhNDfP6vO4CI1p3pp21b9uY-Uv-d33dLZTJlnlG3T-wIjl_1bgFd5OGyhN5GvBh2uqW71VCkOjxIIsUH8iZbA', 6, 1, 4.9),
  ('哈尔滨圣索菲亚大教堂', '黑龙江省哈尔滨市道里区透笼街', '拜占庭式穹顶与绿色洋葱头塔楼构成冰城地标。', 'https://imgs.699pic.com/images/501/703/173.jpg%21list1x.v2', 7, 2, 4.5),
  ('长白山天池', '吉林省白山市抚松县与朝鲜交界', '火山口湖海拔2189米，四季景色迥异，是东北地区的“圣湖”。', 'https://imgs.699pic.com/images/501/703/173.jpg%21list1x.v2', 7, 3, 4.8),
  ('沈阳故宫', '辽宁省沈阳市沈河区沈阳路171号', '清代入关前皇家宫殿，金銮殿、十王亭展示满族宫廷礼制。', 'https://i1.sinaimg.cn/travel/2011/0318/U5230P704DT20110318153610.jpg', 7, 1, 4.6),
  ('镜泊湖吊水楼瀑布', '黑龙江省牡丹江市宁安市', '火山堰塞湖形成的瀑布群，每年秋季“跳水节”极具观赏性。', 'https://images.openai.com/static-rsc-1/ffwUVZHII94xMsaE4odNxXbcvCizOUxTvZ-ppvA62TCdgDys6Z1itUTql0CCn3EhdttcS63p3V1lBud73RE5von49L_lZ7p0tbWCCPTkhmPiixBN6J8Mv1nlijIPN-cLuymDLHrBKP_XjdzvY3WBig', 7, 7, 4.5),
  ('中国雪乡（双峰林场）', '黑龙江省牡丹江市海林市', '积雪期长，雪蘑菇、雪屋顶营造梦幻冬季景观。', 'https://img95.699pic.com/xsj/0q/i8/vk.jpg%21/fh/300', 7, 3, 4.4),
  ('大连星海湾跨海大桥', '辽宁省大连市沙河口区', '现代悬索桥串联星海湾沿岸夜景，是滨海都市地标。', 'https://ak-d.tripcdn.com/images/1mi4612000d5hkjbpE46E_W_400_0_R5_Q90.jpg?proc=source%2Ftrip', 7, 4, 4.5);

commit;

