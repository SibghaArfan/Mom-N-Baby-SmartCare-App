import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RecordsGraphsScreen extends StatelessWidget {
  const RecordsGraphsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Health Records & Graphs"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Records"),
              Tab(text: "Graphs"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _recordsTab(),
            _graphsTab(),
          ],
        ),
      ),
    );
  }

  // ================= RECORDS =================
  Widget _recordsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _section("👩 Mother Records"),
        _streamList("mother_weight", "Weight", "weight", "kg"),
        _streamList("blood_pressure", "BP", null, ""),
        _streamList("glucose_records", "Glucose", "glucose", "mg/dL"),
        const SizedBox(height: 20),
        _section("👶 Baby Records"),
        _streamList("baby_weight", "Weight", "weight", "kg"),
        _streamList("vaccinations", "Vaccine", "vaccineName", ""),
        _streamList("allergies", "Allergy", "allergyName", ""),
        _streamList("milestones", "Milestone", "title", ""),
        _streamList("baby_medical_history", "Medical", "disease", ""),
      ],
    );
  }

  // ================= GRAPH TAB =================
  Widget _graphsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _section("📊 Mother Weight Trend"),
        _graph("mother_weight", "weight"),
        const SizedBox(height: 20),
        _section("📊 Baby Weight Trend"),
        _graph("baby_weight", "weight"),
        const SizedBox(height: 20),
        _section("📊 Glucose Trend"),
        _graph("glucose_records", "glucose"),
        const SizedBox(height: 20),
        _section("📊 Blood Pressure Trend (Systolic)"),
        _bpGraph(),
      ],
    );
  }

  // ================= SECTION TITLE =================
  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // ================= SIMPLE LIST =================
  Widget _streamList(
    String collection,
    String label,
    String? field,
    String unit,
  ) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection(collection)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox();
        }

        final docs = snapshot.data!.docs;

        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            String title = "";

            if (field != null && data[field] != null) {
              title = "$label: ${data[field]} $unit";
            } else if (collection == "blood_pressure") {
              title = "BP: ${data['systolic']}/${data['diastolic']}";
            } else {
              title = label;
            }

            return Card(
              child: ListTile(
                title: Text(title),
                subtitle: Text(
                  data['createdAt'] != null
                      ? DateFormat('dd MMM yyyy, hh:mm a')
                          .format(data['createdAt'].toDate())
                      : "",
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    FirebaseFirestore.instance
                        .collection(collection)
                        .doc(doc.id)
                        .delete();
                  },
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // ================= SIMPLE LINE GRAPH =================
  Widget _graph(String collection, String field) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection(collection)
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final docs = snapshot.data!.docs;

        List<double> values = [];

        for (var d in docs) {
          final data = d.data() as Map<String, dynamic>;
          if (data[field] != null) {
            values.add(double.tryParse(data[field].toString()) ?? 0);
          }
        }

        return Container(
          height: 200,
          padding: const EdgeInsets.all(10),
          child: CustomPaint(
            painter: LineChartPainter(values),
          ),
        );
      },
    );
  }

  // ================= BP GRAPH =================
  Widget _bpGraph() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('blood_pressure')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final docs = snapshot.data!.docs;

        List<double> systolic = [];

        for (var d in docs) {
          final data = d.data() as Map<String, dynamic>;
          if (data['systolic'] != null) {
            systolic.add(double.parse(data['systolic'].toString()));
          }
        }

        return Container(
          height: 200,
          padding: const EdgeInsets.all(10),
          child: CustomPaint(
            painter: LineChartPainter(systolic),
          ),
        );
      },
    );
  }
}

// ================= SIMPLE LINE CHART PAINTER =================
class LineChartPainter extends CustomPainter {
  final List<double> data;

  LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paintLine = Paint()
      ..color = Colors.pink
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    double maxVal = data.reduce((a, b) => a > b ? a : b);

    for (int i = 0; i < data.length; i++) {
      double x = (size.width / (data.length - 1)) * i;
      double y = size.height - (data[i] / maxVal) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
