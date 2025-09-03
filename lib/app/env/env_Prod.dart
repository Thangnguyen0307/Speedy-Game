import 'env.dart';

class ProdConfig implements EnvConfig {
  @override
  String get baseUrl => 'https://speedycount-prod.amazingtech.cc/api';
}
