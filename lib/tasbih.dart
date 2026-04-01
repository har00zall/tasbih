import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:tasbih/Helpers/app_data_helper.dart';
import 'package:tasbih/HiveTypes/zikr_container.dart';
import 'package:vibration/vibration.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key, required this.title});

  final String title;

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int kalimaIndex = 0;
  FlutterRingtonePlayer ringtonePlayer = FlutterRingtonePlayer();
  PageController kalimahListController = PageController();
  TextEditingController newZikrKalimahController = TextEditingController();
  TextEditingController newZikrMaxCountKalimahController =
      TextEditingController();

  late List<Kalimah> kalimahs;
  late Kalimah selectedZikr;

  @override
  void initState() {
    updateKalimahs();

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    newZikrKalimahController.dispose();
    newZikrMaxCountKalimahController.dispose();
    kalimahListController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(235, 4, 67, 67),
        title: Text(
          widget.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 30,
              fontFamily: "B Nazanin"),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await addNewZikr();

              updateKalimahs();
            },
            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          )
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 255, 255, 255),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                        offset: Offset(0, 1),
                        color: Color.fromARGB(115, 0, 0, 0),
                        blurRadius: 0.5,
                        spreadRadius: 0.5)
                  ]),
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.antiAlias,
                alignment: AlignmentDirectional.topEnd,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: kalimahs.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () async {
                              await confirmToDeleteKalimah(kalimaIndex);

                              updateKalimahs();
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline_sharp,
                              color: Colors.black,
                            ),
                          ),
                  ),
                  FittedBox(
                    fit: BoxFit.fitWidth,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        kalimaIndex > kalimahs.length - 1
                            ? "Press the (+) Button on the Top Right Corner \nTo Add New Zikr"
                            : kalimahs[kalimaIndex].text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color.fromARGB(255, 81, 85, 80),
                            fontWeight: FontWeight.bold,
                            // fontSize: kalimahs[kalimaIndex].fontSize,
                            fontFamily: "B Nazanin"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 100,
            child: PageView.builder(
              controller: kalimahListController,
              onPageChanged: (value) {
                setState(() {
                  kalimaIndex = value;
                });
              },
              itemCount: kalimahs.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                            offset: Offset(0, 1),
                            color: Color.fromARGB(115, 0, 0, 0),
                            blurRadius: 0.5,
                            spreadRadius: 0.5)
                      ]),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(0),
                      child: Text(
                        kalimahs[index].text.replaceAll(RegExp("\n"), ''),
                        style: const TextStyle(
                            color: Color.fromARGB(255, 81, 85, 80),
                            fontWeight: FontWeight.bold,
                            fontFamily: "B Nazanin"),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          GestureDetector(
            onTap: () async {
              setState(() {
                if (kalimahs.isEmpty) return;

                if (kalimahs[kalimaIndex].currentCount <
                        kalimahs[kalimaIndex].maxCount ||
                    kalimahs[kalimaIndex].maxCount == 0) {
                  kalimahs[kalimaIndex].currentCount++;

                  if (kalimahs[kalimaIndex].currentCount <
                          kalimahs[kalimaIndex].maxCount ||
                      kalimahs[kalimaIndex].maxCount == 0) {
                    vibrate(100);
                  }

                  if (kalimahs[kalimaIndex].currentCount ==
                      kalimahs[kalimaIndex].maxCount) {
                    ringtonePlayer.playNotification();
                    vibrate(1000);

                    if (kalimahs.length > 1) {
                      _resetCount();

                      if (kalimaIndex < kalimahs.length - 1) {
                        kalimahListController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.linear);
                      } else {
                        kalimahListController.animateTo(0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.linear);
                      }
                    }
                  }
                }
              });
            },
            child: Container(
              height: 400,
              decoration: const BoxDecoration(
                  color: Color.fromARGB(235, 4, 67, 67),
                  boxShadow: [
                    BoxShadow(
                        offset: Offset(1, 1),
                        color: Color.fromARGB(1, 1, 1, 1),
                        blurRadius: 0.5,
                        spreadRadius: 0.5)
                  ]),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8, top: 8),
                      child: IconButton(
                        icon: const Icon(
                          Icons.refresh_sharp,
                          size: 30,
                          weight: 100,
                        ),
                        style: const ButtonStyle(
                          backgroundColor:
                              MaterialStatePropertyAll(Colors.white),
                          foregroundColor: MaterialStatePropertyAll(
                              Color.fromARGB(255, 81, 85, 80)),
                          textStyle: MaterialStatePropertyAll(
                            TextStyle(
                              color: Color.fromARGB(255, 81, 85, 80),
                              fontWeight: FontWeight.bold,
                              fontFamily: "B Nazanin",
                            ),
                          ),
                        ),
                        onPressed: _resetCount,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color.fromARGB(255, 255, 255, 255),
                                width: 4),
                          ),
                          child: Center(
                            child: Text(
                              kalimaIndex > kalimahs.length - 1
                                  ? "0"
                                  : kalimahs[kalimaIndex]
                                      .currentCount
                                      .toString(),
                              style: const TextStyle(
                                  color: Color.fromARGB(255, 222, 224, 222),
                                  fontSize: 40,
                                  fontFamily: "B Nazanin"),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resetCount() {
    if (kalimahs.isEmpty) return;

    setState(() {
      kalimahs[kalimaIndex].currentCount = 0;
    });
  }

  void updateKalimahs() {
    setState(() {
      kalimahs = List.empty(growable: true);
      if (AppDataHelper.zikrBox.isNotEmpty) {
        for (int i = 0; i < AppDataHelper.zikrBox.length; i++) {
          ZikrContainer zikrContainer =
              AppDataHelper.zikrBox.getAt(i) as ZikrContainer;
          var newKalimah = Kalimah(
            text: zikrContainer.zikrText,
            maxCount: zikrContainer.maxCount,
          );
          kalimahs.add(newKalimah);

          if (kalimaIndex > kalimahs.length - 1) {
            kalimaIndex--;
          }
        }
      }
    });
  }

  Future<void> addNewZikr() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: "Zikr Expression",
                ),
                keyboardType: TextInputType.text,
                controller: newZikrKalimahController,
              ),
              TextField(
                decoration: const InputDecoration(
                    labelText: "Zikr Count", hintText: "0"),
                keyboardType: TextInputType.number,
                controller: newZikrMaxCountKalimahController,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () {
                  // safeNew
                  ZikrContainer newKalimah = ZikrContainer(
                      zikrText: newZikrKalimahController.value.text,
                      maxCount: int.tryParse(
                              newZikrMaxCountKalimahController.value.text) ??
                          0);

                  if (newKalimah.zikrText.isEmpty) return;
                  AppDataHelper.zikrBox.add(newKalimah);

                  newZikrKalimahController.clear();
                  newZikrMaxCountKalimahController.clear();

                  Navigator.pop(context);
                },
                child: const Text("Create")),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel"))
          ],
        );
      },
    );
  }

  Future<void> confirmToDeleteKalimah(int kalimahIndex) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
              "Do you want to delete this Zikr ? (${(AppDataHelper.zikrBox.getAt(kalimahIndex) as ZikrContainer).zikrText})"),
          actions: [
            TextButton(
                onPressed: () {
                  // Delete
                  if (kalimahIndex >= AppDataHelper.zikrBox.length) return;
                  AppDataHelper.zikrBox.deleteAt(kalimahIndex);

                  Navigator.pop(context);
                },
                child: const Text("Yes")),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("No"))
          ],
        );
      },
    );
  }

  Future<void> vibrate(int duration, {int amp = -1}) async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: duration);
    }
  }
}

class Kalimah {
  Kalimah({required this.text, required this.maxCount});

  final String text;
  final int maxCount;
  late int currentCount = 0;
}
