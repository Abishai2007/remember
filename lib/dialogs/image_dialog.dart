import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/photos/photos.dart';
import 'package:remem_me/services/bible_query_service.dart';
import 'package:repository_http/repository_http.dart';

class ImageDialog extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ImageDialogState();
  }
}

class _ImageDialogState extends State<ImageDialog> {
  final searchController = TextEditingController();
  List<Photo> photos = const [];

  @override
  Widget build(BuildContext ctx) {
    return Dialog(
        child: Column(children: [
      TextField(
          controller: searchController,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.all(12),
            suffixIcon: IconButton(
                icon: Icon(Icons.search_rounded), onPressed: _search),
          )),
      Expanded(
          child: ListView(
              children: photos.map((photo) => _photo(photo)).toList())),
    ]));
  }

  void _search() async {
    final uri = await uriFromAddress(
        'image_server',
        BIBLE_SERVER,
        '/unsplash/search/photos',
        {'query': searchController.text, 'per_page': 20.toString()});
    final response = await http.get(uri);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    final items = json.decode(response.body)['results'] as List<dynamic>;
    setState(() {
      photos = items.map((item) => Photo.fromJson(item)).toList();
    });
  }

  Widget _photo(Photo photo) {
    return SizedBox.fromSize(
        size: Size.fromHeight(40.0),
        child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.center,
            child: CachedNetworkImage(
              imageUrl: photo.thumb,
            )));
  }
}
