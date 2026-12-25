import 'dart:io';

import 'package:dart_core_extensions/dart_core_extensions.dart';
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
    Platform.isAndroid
        ? 'storage/emulated/0/Download/Telegram'
        : '/home/thancoder/Documents/PDF',
  );
  List<File> files = [];
  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      files.clear();
      if (dir.existsSync()) {
        for (var f in dir.listSync()) {
          if (!f.path.endsWith('.pdf')) continue;
          files.add(f.file);
        }
        files.sort((a, b) => b.size.compareTo(a.size));
        setState(() {});
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(onPressed: _fetch, icon: Icon(Icons.refresh_outlined)),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListView.separated(
        itemBuilder: (context, index) => routeWidget(files[index]),
        separatorBuilder: (context, index) => SizedBox(height: 10),
        itemCount: files.length,
      ),
    );
  }

  Widget routeWidget(File f) {
    return ListTile(
      tileColor: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: .circular(12)),
      title: Text(f.name),
      subtitle: Text('Size: ${f.toFileSizeLabel()}'),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MyReader(path: f.path)),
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
