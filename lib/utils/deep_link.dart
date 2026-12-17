import 'constants.dart';

String? deepLinkToPath(Uri uri) {
  final bool isOurScheme = AppConstants.deepLinkSchemes.contains(
    uri.scheme.toLowerCase(),
  );
  if (!isOurScheme) return null;

  final String host = uri.host.toLowerCase();
  final String path = uri.path;
  final String combined = host.isEmpty ? path : '/$host$path';
  final String normalized = combined.isEmpty ? '/' : combined;

  return Uri(
    path: normalized,
    queryParameters: uri.queryParameters.isEmpty ? null : uri.queryParameters,
  ).toString();
}
