import 'package:ai_mentor/core/storage/local_cache_service.dart';
import 'package:ai_mentor/features/courses/repositories/courses_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('preview fetch keeps the full offline catalog', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var offline = false;
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        if (offline) {
          handler.reject(DioException(requestOptions: options));
          return;
        }
        final limit = options.queryParameters['limit'] as int;
        handler.resolve(Response<List<dynamic>>(
          requestOptions: options,
          data: List<dynamic>.generate(limit, (i) => <String, dynamic>{'id': i}),
        ));
      }));
    final repo = CoursesRepository(dio, LocalCacheService(prefs));

    await repo.fetchCourses(); // Courses screen: 50
    await repo.fetchCourses(limit: 20); // Dashboard: 20
    offline = true;

    expect((await repo.fetchCourses()).length, 50);
    expect((await repo.fetchCourses(limit: 20)).length, 20);
  });
}