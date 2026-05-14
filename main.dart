import 'package:flutter/cupertino.dart';

void main() {
  runApp(const ParkingSystemApp());
}

class ParkingRecord {
  String plate;
  DateTime entryTime;
  DateTime? exitTime;
  double fee;

  ParkingRecord({
    required this.plate,
    required this.entryTime,
    this.exitTime,
    this.fee = 0,
  });
}

class ParkingSystemApp extends StatelessWidget {
  const ParkingSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Parking System',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  final TextEditingController plateController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  final List<ParkingRecord> records = [];
  final double ratePerHour = 20.0;

  String message = "";
  ParkingRecord? receipt;

  void vehicleEnter() {
    if (plateController.text.isEmpty) {
      setState(() => message = "Please enter plate number.");
      return;
    }

    String plate = plateController.text.toUpperCase();

    bool exists =
    records.any((r) => r.plate == plate && r.exitTime == null);
    if (exists) {
      setState(() => message = "Vehicle already parked!");
      return;
    }

    setState(() {
      records.add(
        ParkingRecord(plate: plate, entryTime: DateTime.now()),
      );
      message = "Vehicle successfully entered.";
      plateController.clear();
    });
  }

  void vehicleExit() {
    if (searchController.text.isEmpty) {
      setState(() {
        message = "Please select plate number.";
        receipt = null;
      });
      return;
    }

    String plate = searchController.text.toUpperCase();

    ParkingRecord? record = records.firstWhere(
          (r) => r.plate == plate && r.exitTime == null,
      orElse: () => ParkingRecord(plate: '', entryTime: DateTime.now()),
    );

    if (record.plate.isEmpty) {
      setState(() {
        message = "Vehicle not found!";
        receipt = null;
      });
      return;
    }

    record.exitTime = DateTime.now();
    int minutes =
        record.exitTime!.difference(record.entryTime).inMinutes;
    record.fee = (minutes / 60).ceil() * ratePerHour;

    setState(() {
      receipt = record;
      message = "Payment computed successfully.";
      searchController.clear();
    });
  }

  void showDialogMessage(String text) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text("Notice"),
        content: Text(text),
        actions: [
          CupertinoDialogAction(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text("Parking System"),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(child: _currentPage()),
            CupertinoTabBar(
              currentIndex: currentIndex,
              onTap: (i) => setState(() => currentIndex = i),
              items: const [
                BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.arrow_down_circle),
                    label: "Entry"),
                BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.arrow_up_circle),
                    label: "Exit"),
                BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.doc_text),
                    label: "Records"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentPage() {
    switch (currentIndex) {
      case 0:
        return entryPage();
      case 1:
        return exitPage();
      default:
        return recordsPage();
    }
  }

  Widget entryPage() {
    return pageWrapper(
      Column(
        children: [
          title("Vehicle Entry"),
          iosCard(
            CupertinoTextField(
              controller: plateController,
              placeholder: "Plate Number",
            ),
          ),
          iosButton("Vehicle Entered", vehicleEnter),
          messageLabel(),
        ],
      ),
    );
  }

  Widget exitPage() {
    List<ParkingRecord> active =
    records.where((r) => r.exitTime == null).toList();

    return pageWrapper(
      Column(
        children: [
          title("Vehicle Exit"),
          iosCard(
            CupertinoTextField(
              controller: searchController,
              placeholder: "Search Plate Number",
            ),
          ),
          iosButton("Compute & Pay", vehicleExit),
          if (receipt != null)
            iosButton("Print Receipt",
                    () => showDialogMessage("Receipt Printed!")),
          messageLabel(),
          if (active.isNotEmpty)
            iosCard(
              Column(
                children: active
                    .map((r) => CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () =>
                  searchController.text = r.plate,
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.plate),
                      Text(
                          "${r.entryTime.hour}:${r.entryTime.minute.toString().padLeft(2, '0')}"),
                    ],
                  ),
                ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget recordsPage() {
    return pageWrapper(
      Column(
        children: [
          title("Parking Records"),
          iosButton("Print All Receipts", () {
            if (records.every((r) => r.exitTime == null)) {
              showDialogMessage("No exited vehicles yet.");
            } else {
              showDialogMessage("All receipts printed.");
            }
          }),
          ...records.map(
                (r) => iosCard(
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(r.plate),
                  Text(r.exitTime == null
                      ? "IN PARKING"
                      : "₱${r.fee.toStringAsFixed(2)}"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget pageWrapper(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  Widget iosButton(String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: CupertinoButton.filled(
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }

  Widget iosCard(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: CupertinoColors.systemGrey4,
            blurRadius: 6,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 26, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget messageLabel() {
    if (message.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        message,
        style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: CupertinoColors.systemBlue),
      ),
    );
  }
}
