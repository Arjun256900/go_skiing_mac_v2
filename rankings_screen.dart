import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_skiing_mac_v2/database_helper.dart';
import 'package:go_skiing_mac_v2/home_screen.dart';

class RankingsScreen extends StatefulWidget {
  final int? newId;
  const RankingsScreen({super.key, this.newId});
  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  late Future<List<Map<String, dynamic>>> rankings;

  @override
  void initState() {
    super.initState();
    getRankings();
  }

  Future<void> getRankings() async {
    final db = DatabaseHelper.instance;
    rankings = db.getRankings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Rankings",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            Get.offAll(HomeScreen());
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: .all(20),
          child: FutureBuilder(
            future: rankings,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: const CircularProgressIndicator());
              }
              if (snapshot.hasData && snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    "No Raning",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Center(child: Text("Sorry, something went wrong"));
              }
              final data = snapshot.data!;

              return SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    border: TableBorder.all(),
                    columns: [
                      DataColumn(label: Text("Ranking")),
                      DataColumn(label: Text("Player name")),
                      DataColumn(label: Text("Coins")),
                      DataColumn(label: Text("Duration")),
                      DataColumn(label: Text("Obstacles crossed")),
                    ],
                    rows: List.generate(data.length, (index) {
                      final row = data[index];
                      final current = row['id'] == widget.newId;
                      return DataRow(
                        selected: current,
                        cells: [
                          DataCell(Text((index + 1).toString())),
                          DataCell(Text(row['name'])),
                          DataCell(Text(row['coins'].toString())),
                          DataCell(Text(row['time'].toString())),
                          DataCell(Text(row['obstacles'].toString())),
                        ],
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
