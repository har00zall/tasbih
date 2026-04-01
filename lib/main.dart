import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:tasbih/Helpers/app_data_helper.dart';
import 'package:tasbih/HiveTypes/zikr_container.dart';
import 'package:tasbih/tasbih.dart';

void main() async {
  await initializeHiveBox();

  runApp(const MyApp());
}

Future<void> initializeHiveBox() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ZikrContainerAdapter());

  // Hive.deleteBoxFromDisk("zikrDataBox");
  // Hive.deleteBoxFromDisk("notes");
  AppDataHelper.zikrBox = await Hive.openBox("zikrDataBox");

  if (AppDataHelper.zikrBox.isEmpty) {
    List<ZikrContainer> newZikr = List.empty(growable: true);
    newZikr.add(ZikrContainer(zikrText: "Subhanallah", maxCount: 33));
    newZikr.add(ZikrContainer(zikrText: "Alhamdulillah", maxCount: 33));
    newZikr.add(ZikrContainer(zikrText: "Allahu Akbar", maxCount: 34));

    AppDataHelper.zikrBox.addAll(newZikr);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tasbih Virtual',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TasbihPage(title: "Tasbih"),
    );
  }
}
