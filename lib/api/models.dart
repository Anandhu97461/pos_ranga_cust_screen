// DTOs for the Customer Display Agent local API.

/// Response body for GET /ping.
class PingResponse {
  final String status;
  final String version;

  const PingResponse({required this.status, required this.version});

  Map<String, dynamic> toJson() => {
        'status': status,
        'version': version,
      };
}

/// Response body for GET /customer/status.
class CustomerStatusResponse {
  final bool opened;
  final int monitor;
  final bool fullscreen;
  final String? url;

  const CustomerStatusResponse({
    required this.opened,
    required this.monitor,
    required this.fullscreen,
    this.url,
  });

  Map<String, dynamic> toJson() => {
        'opened': opened,
        'monitor': monitor,
        'fullscreen': fullscreen,
        if (url != null) 'url': url,
      };
}
