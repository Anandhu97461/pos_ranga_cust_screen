import 'package:flutter/material.dart';
import 'package:pos_ranga_cust_screen/webview/webview_controller.dart';

/// The root widget for the Customer Display Agent.
///
/// The application window starts hidden. When the merchant website calls
/// POST /customer/open, the window is positioned on the secondary monitor
/// and shown. This widget simply renders the WebView2 content full-bleed.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Customer Display Agent',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: WebViewControllerWrapper.instance.isInitialised
            ? WebViewControllerWrapper.instance.widget
            : const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
      ),
    );
  }
}
