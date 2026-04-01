import 'package:hive/hive.dart';

part 'zikr_container.g.dart';

@HiveType(typeId: 1)
class ZikrContainer{
  ZikrContainer({required this.zikrText, required this.maxCount});
  
  @HiveField(0)
  String zikrText;

  @HiveField(1)
  int maxCount;
}
