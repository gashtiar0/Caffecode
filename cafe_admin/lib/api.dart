import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiException implements Exception {
  final int statusCode;
  ApiException(this.statusCode);

  @override
  String toString() => 'ApiException($statusCode)';
}

/// هەموو پەیوەندییەکان بە باک ئیندەوە تەنها لێرەدان.
class Api {
  Api._();
  static final Api instance = Api._();

  static const _timeout = Duration(seconds: 15);
  static const _configuredUrl = String.fromEnvironment('API_URL');

  /// 10.0.2.2 لەناو ئیمولەیتەری ئەندرۆیددا واتە کۆمپیوتەرەکە.
  static String get _defaultUrl {
    if (_configuredUrl.isNotEmpty) return _configuredUrl;
    final emulator = kDebugMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return emulator ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
  }


  /// تاقیکردنەوەکان دەتوانن سێرڤەرێکی ساختە لێرە دابنێن.
  http.Client client = http.Client();

  late SharedPreferences _prefs;
  String baseUrl = _defaultUrl;
  String? _token;
  final ValueNotifier<bool> loggedIn = ValueNotifier(false);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    baseUrl = _prefs.getString('base_url') ?? _defaultUrl;
    _token = _prefs.getString('token');
    loggedIn.value = _token != null;
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _send(String method, String path, {Map<String, dynamic>? body}) async {
    final request = http.Request(method, Uri.parse('$baseUrl/api/admin$path'))..headers.addAll(_headers);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = json.encode(body);
    }
    return _read(await http.Response.fromStream(await client.send(request).timeout(_timeout)).timeout(_timeout));
  }

  Future<dynamic> _read(http.Response response) async {
    if (response.statusCode == 401) await _clearToken();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode);
    }
    return json.decode(response.body);
  }

  Future<void> _clearToken() async {
    _token = null;
    await _prefs.remove('token');
    loggedIn.value = false;
  }

  Future<void> login(String url, String email, String password) async {
    url = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (!url.startsWith('http://') && !url.startsWith('https://')) url = 'http://$url';
    baseUrl = url;

    final data = await _send('POST', '/login', body: {'email': email.trim(), 'password': password});
    _token = data['token'];
    await _prefs.setString('base_url', baseUrl);
    await _prefs.setString('token', _token!);
    loggedIn.value = true;
  }

  Future<void> logout() async {
    try {
      await _send('POST', '/logout');
    } catch (_) {
      // تەنانەت ئەگەر سێرڤەر وەڵام نەداتەوە، لەم ئامێرە دەچینە دەرەوە
    }
    await _clearToken();
  }

  Future<List<CafeOrder>> orders(String status) async {
    final data = await _send('GET', '/orders?status=$status');
    return (data['data'] as List).map((o) => CafeOrder.fromJson(o)).toList();
  }

  Future<void> completeOrder(int id) => _send('POST', '/orders/$id/complete');
  Future<void> deleteOrder(int id) => _send('DELETE', '/orders/$id');

  Future<List> products() async => (await _send('GET', '/products'))['data'];

  Future<void> addProduct(String name, double price, String category, {Uint8List? image, String? imageName}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/admin/products/add'))
      ..headers.addAll(_headers)
      ..fields['name'] = name
      ..fields['price'] = price.toString()
      ..fields['category'] = category;
    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', image, filename: imageName ?? 'image.jpg'));
    }
    const uploadTimeout = Duration(seconds: 60);
    await _read(await http.Response.fromStream(await client.send(request).timeout(uploadTimeout)).timeout(uploadTimeout));
  }

  Future<void> updateProduct(int id, String name, double price, String category) =>
      _send('PUT', '/products/$id', body: {'name': name, 'price': price, 'category': category});
  Future<void> setAvailable(int id, bool value) =>
      _send('PUT', '/products/$id/availability', body: {'is_available': value});
  Future<void> deleteProduct(int id) => _send('DELETE', '/products/$id');

  Future<List> tables() async => (await _send('GET', '/tables'))['data'];
  Future<void> addTable(String number) => _send('POST', '/tables', body: {'table_number': number});
  Uri printUri(String printPath) => Uri.parse('$baseUrl$printPath');

  Future<Map<String, dynamic>> analytics() async => await _send('GET', '/analytics');
}
