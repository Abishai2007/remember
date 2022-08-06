import 'dart:convert';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/photos/photos.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

class ImageDialog extends StatefulWidget {
  const ImageDialog({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _ImageDialogState();
  }
}

class _ImageDialogState extends State<ImageDialog> {
  final searchController = TextEditingController();
  List<Photo> photos = const [];

  @override
  void initState() {
    super.initState();
    _random();
  }

  @override
  Widget build(BuildContext ctx) {
    return Dialog(
        child: Column(children: [
      TextField(
        controller: searchController,
        decoration: InputDecoration(
          labelText: L10n.of(context).t8('Photo.unsplash'),
          contentPadding: const EdgeInsets.all(12),
          suffixIcon:
              IconButton(icon: const Icon(Icons.search_rounded), onPressed: _search),
        ),
        onSubmitted: (_) => _search(),
      ),
      Expanded(
          child: Padding(
              padding: const EdgeInsets.all(8),
              child: GridView.extent(
                  maxCrossAxisExtent: 512,
                  children: photos.map((photo) => _card(photo)).toList()))),
    ]));
  }

  void _random() async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/photos/random', {
      'content_filter': 'high',
      'count': 24.toString(),
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    final response = await http.get(uri);
    debugPrint('Random photos response status: ${response.statusCode}');
    debugPrint(
        'Response body: ${response.body.substring(0, min(response.body.length, 100))}');
    final items = json.decode(response.body) as List<dynamic>;
    setState(() {
      photos = items.map((item) => Photo.fromJson(item)).toList();
    });
  }

  void _search() async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/search/photos', {
      'query': searchController.text, 'per_page': 24.toString(),
      'lang': L10n.of(context).locale.languageCode, // todo: allow zh-TW
      // see https://unsplash.com/documentation#supported-languages
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    final response = await http.get(uri);
    debugPrint('Search photos response status: ${response.statusCode}');
    final items = json.decode(response.body)['results'] as List<dynamic>;
    setState(() {
      photos = items.map((item) => Photo.fromJson(item)).toList();
    });
  }

  Widget _card(Photo photo) {
    return Padding(
        padding: const EdgeInsets.all(4),
        child: Stack(fit: StackFit.expand, children: [
          GestureDetector(
            child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: CachedNetworkImage(
                  errorWidget: (ctx, url, err) => const SizedBox.shrink() ,
                  imageUrl: photo.small,
                )),
            onTap: () async {
              Navigator.of(context).pop(photo.regular);
              final sourceUri = Uri.parse(photo.download);
              final proxyUri = await uriFromAddress(Settings.IMAGE_SERVER,
                  '/unsplash${sourceUri.path}', sourceUri.queryParameters);
              http.get(proxyUri);
            },
          ),
          Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: InkWell(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  alignment: Alignment.centerRight,
                  color: Colors.black26,
                  height: 32,
                  child: Text(L10n.of(context).t8('Photo.by', [photo.author]),
                      style: AppTheme.dark.textTheme.overline),
                ),
                onTap: () async {
                  final url = photo.profile;
                  if (await canLaunch(url)) {
                    await launch(photo.profile);
                  }
                },
              ))
        ]));
  }
}
