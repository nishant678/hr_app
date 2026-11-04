import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_app/data/exception/app_exceptions.dart';
import 'package:hr_app/data/network/network_api_services.dart';

class ResponseAdapter implements HttpClientAdapter {
  ResponseAdapter(this.status, this.body);
  final int status;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    '400 preserves the face validation reason instead of a TypeError',
    () async {
      final dio = Dio()
        ..httpClientAdapter = ResponseAdapter(
          400,
          '{"error":"MASK_DETECTED: Remove your mask"}',
        );
      final api = NetworkApiService(dio: dio);
      await expectLater(
        api.postApi('http://localhost/api/face/register', {}),
        throwsA(
          isA<BadRequestException>().having(
            (e) => e.toString(),
            'reason',
            contains('MASK_DETECTED'),
          ),
        ),
      );
    },
  );

  test('422 validation message reaches the UI', () async {
    final dio = Dio()
      ..httpClientAdapter = ResponseAdapter(
        422,
        '{"message":"FACE_BLURRY: Hold steady"}',
      );
    await expectLater(
      NetworkApiService(dio: dio).getApi('http://localhost/test'),
      throwsA(
        isA<BadRequestException>().having(
          (e) => e.toString(),
          'reason',
          contains('FACE_BLURRY'),
        ),
      ),
    );
  });

  test('successful registration response remains available', () async {
    final dio = Dio()
      ..httpClientAdapter = ResponseAdapter(
        200,
        '{"success":true,"data":{"registered":true}}',
      );
    final result = await NetworkApiService(
      dio: dio,
    ).getApi('http://localhost/test');
    expect(result['data']['registered'], isTrue);
  });
}
