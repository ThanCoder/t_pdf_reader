import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader_example/my_reader.dart';
import 'package:t_pdf_reader_example/thumb_page.dart';
import 'package:than_pkg/than_pkg.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TWidgets.instance.
  if (Platform.isAndroid) {
    ThanPkg.android.app.toggleKeepScreenOn(isKeep: true);
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const MyApp(),
      theme: ThemeData.light(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool dropEnable = true;

  final dir = Directory(
    Platform.isAndroid ? 'storage/emulated/0' : '/home/thancoder/Documents/PDF',
  );
  List<String> files = [];
  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      if (dir.existsSync()) {
        for (var f in dir.listSync()) {
          if (!f.path.endsWith('.pdf')) continue;
          files.add(f.path);
        }
        setState(() {});
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: DropTarget(
        enable: dropEnable,
        onDragDone: (details) async {
          if (details.files.isEmpty) return;
          final file = details.files.first;
          if (!file.path.endsWith('.pdf')) return;
          setState(() {
            dropEnable = false;
          });
          await goReader(file.path);
          setState(() {
            dropEnable = true;
          });
        },
        child: bodyWidget,
      ),
      floatingActionButton: _action(),
    );
  }

  FloatingActionButton _action() {
    return FloatingActionButton(
      onPressed: () async {
        try {
          if (!await ThanPkg.platform.isStoragePermissionGranted()) {
            await ThanPkg.platform.requestStoragePermission();
          }
          _fetch();
        } catch (e) {
          debugPrint(e.toString());
        }
      },
    );
  }

  Widget get bodyWidget {
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 120),
            ListTile(
              title: Text('Thumbnail Gen'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ThumbPage(dir: dir)),
                );
              },
            ),
            ...files.map((e) => routeWidget(e)),
          ],
        ),
      ),
    );
  }

  Widget routeWidget(String path) {
    final name = path.split('/').last;
    return ListTile(
      tileColor: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: .circular(12)),
      title: Text(name),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MyReader(path: path)),
        );
      },
    );
  }

  Future<void> goReader(String path) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MyReader(path: path)),
    );
  }
}
