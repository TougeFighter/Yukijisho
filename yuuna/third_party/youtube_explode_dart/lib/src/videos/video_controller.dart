import 'dart:convert';

import 'package:meta/meta.dart';

import '../../youtube_explode_dart.dart';
import '../reverse_engineering/fixed_versions.dart';
import '../reverse_engineering/pages/watch_page.dart';
import '../reverse_engineering/player/player_response.dart';

@internal
class VideoController {
  @protected
  final YoutubeHttpClient httpClient;

  VideoController(this.httpClient);

  Future<PlayerResponse> getPlayerResponse(
      VideoId videoId, YoutubeApiClient client,
      {WatchPage? watchPage}) async {
    final payload =
        json.decode(json.encode(client.payload)) as Map<String, dynamic>;
    assert(payload['context'] != null, 'client must contain a context');
    assert(payload['context']!['client'] != null,
        'client must contain a context.client');

    final userAgent = payload['context']!['client']!['userAgent'] as String?;
    final ytCfg = watchPage?.ytCfg;
    // Hotfix for https://github.com/Hexer10/youtube_explode_dart/issues/363
    if (ytCfg?.containsKey('STS') ?? false) ytCfg!['STS'] = fixedSignatureTimestamp;

    final body = {
      ...payload,
      'videoId': videoId.value,
      if (ytCfg?.containsKey('STS') ?? false)
        'playbackContext': {
          'contentPlaybackContext': {
            'html5Preference': 'HTML5_PREF_WANTS',
            'signatureTimestamp': ytCfg!['STS'].toString()
          }
        }
    };
    final clientName = body['context']!['client']!['clientName'];
    if (clientName == 'IOS' || clientName == 'VISIONOS') {
      body['context']!['client']!['visitorData'] =
          await _extractVisitorData(httpClient, client);
    }
    final visitorData = body['context']!['client']!['visitorData'] as String?;

    final content = await httpClient.postString(
      client.apiUrl,
      body: body,
      headers: {
        if (userAgent != null) 'User-Agent': userAgent,
        'X-Youtube-Client-Name': clientName == 'VISIONOS'
            ? '101'
            : payload['context']!['client']!['clientName'],
        'X-Youtube-Client-Version':
            payload['context']!['client']!['clientVersion'],
        if (ytCfg != null)
          'X-Goog-Visitor-Id': ytCfg['INNERTUBE_CONTEXT']['client']
              ['visitorData']
        else if (clientName == 'VISIONOS' && visitorData != null)
          'X-Goog-Visitor-Id': visitorData,
        'Origin': 'https://www.youtube.com',
        'Sec-Fetch-Mode': 'navigate',
        'Content-Type': 'application/json',
        if (watchPage != null) 'Cookie': watchPage.cookieString,
        ...client.headers,
      },
    );
    return PlayerResponse.parse(content);
  }

  String? _visitorData;

  Future<String> _extractVisitorData(
      YoutubeHttpClient http, YoutubeApiClient client) async {
    if (_visitorData != null) {
      return _visitorData!;
    }

    final userAgent = client.payload['context']['client']['userAgent'];

    try {
      var response = await http
          .getString('https://www.youtube.com/sw.js_data', headers: {
        if (userAgent != null) 'User-Agent': userAgent,
        'Content-Type': 'application/json',
      });

      if (response.startsWith(")]}'")) {
        response = response.substring(4);
      }

      final data = json.decode(response) as List<dynamic>;
      final value = data[0][2][0][0][13];
      if (value is String && value.isNotEmpty) {
        return _visitorData = value;
      }
    } catch (_) {
      // Fall back to the visitor data from the YouTube home page.
    }

    final html = await http.getString('https://www.youtube.com/', headers: {
      if (userAgent != null) 'User-Agent': userAgent,
    });
    final match = RegExp(r'"VISITOR_DATA":"([^"]+)"').firstMatch(html);
    if (match == null) {
      throw const FormatException('Could not extract visitor data');
    }
    return _visitorData = match.group(1)!;
  }
}
