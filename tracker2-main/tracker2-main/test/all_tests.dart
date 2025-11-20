import 'crypto_model_test.dart' as crypto_model;
import 'widget_test.dart' as widget;
import 'integration_test.dart' as integration;
import 'api_service_test.dart' as api_service;
import 'supabase_service_test.dart' as supabase_service;

void main() {
  crypto_model.main();
  widget.main();
  integration.main();
  api_service.main();
  supabase_service.main();
}
