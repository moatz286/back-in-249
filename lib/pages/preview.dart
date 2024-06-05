import 'package:flutter/material.dart';

class AssetPreviewPage extends StatefulWidget {
  final List<AssetEntity> assets;

  AssetPreviewPage(this.assets);

  @override
  _AssetPreviewPageState createState() => _AssetPreviewPageState();
}

class _AssetPreviewPageState extends State<AssetPreviewPage> {
  List<AssetEntity> _selectedAssets = [];

  Future<void> _selectAssets() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AssetsPreviewPage()),
    );
    if (result != null) {
      setState(() {
        _selectedAssets = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Images'),
      ),
      body: GridView.count(
        crossAxisCount: 3,
        children: widget.assets.map((asset) {
          return GestureDetector(
            onTapUp: (details) async {
              if (_selectedAssets.contains(asset)) {
                setState(() {
                  _selectedAssets.remove(asset);
                });
              } else {
                setState(() {
                  _selectedAssets.add(asset);
                });
              }
            },
            child: Image.network(
              asset?.thumb.filePath ?? '',
              fit: BoxFit.cover,
            ),
          );
        }).toList(),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () async {
          Navigator.pop(context, _selectedAssets);
        },
        label: Text('Select'),
      ),
    );
  }
}

class AssetsPreviewPage extends StatefulWidget {
  @override
  _AssetsPreviewPageState createState() => _AssetsPreviewPageState();
}

class _AssetsPreviewPageState extends State<AssetsPreviewPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Images'),
      ),
      body: Center(
        child: Text('Select Images'),
      ),
    );
  }
}