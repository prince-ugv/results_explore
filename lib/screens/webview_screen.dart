import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;
  final String? forceBoard; // Optional: force board selection

  const WebViewScreen({
    super.key,
    required this.url,
    required this.title,
    this.forceBoard,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? controller;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  bool isWebViewSupported = false;

  @override
  void initState() {
    super.initState();
    _checkPlatformSupport();
  }

  void _checkPlatformSupport() {
    if (kIsWeb) {
      isWebViewSupported = false;
      _launchInBrowser();
    } else if (Platform.isWindows || Platform.isLinux) {
      isWebViewSupported = false;
      _showDesktopFallback();
    } else if (Platform.isAndroid || Platform.isIOS) {
      isWebViewSupported = true;
    } else {
      isWebViewSupported = false;
      _showDesktopFallback();
    }
  }

  void _showDesktopFallback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _launchInBrowser();
    });
  }

  Future<void> _launchInBrowser() async {
    try {
      final uri = Uri.parse(widget.url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        setState(() {
          hasError = true;
          errorMessage = 'Cannot open URL in browser';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        errorMessage = 'Error launching browser: $e';
        isLoading = false;
      });
    }
  }

  void _refresh() {
    if (!isWebViewSupported) {
      _launchInBrowser();
      return;
    }
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      controller?.reload();
    } catch (e) {
      setState(() {
        hasError = true;
        errorMessage = 'Refresh failed: $e';
        isLoading = false;
      });
    }
  }

  void _goBack() async {
    if (!isWebViewSupported || controller == null) {
      return;
    }
    try {
      if (await controller!.canGoBack()) {
        controller!.goBack();
      }
    } catch (e) {
      print('Go back failed: $e');
    }
  }

  void _goForward() async {
    if (!isWebViewSupported || controller == null) {
      return;
    }
    try {
      if (await controller!.canGoForward()) {
        controller!.goForward();
      }
    } catch (e) {
      print('Go forward failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Remove reload button from homepage appbar
          if (widget.title.toLowerCase() != 'home')
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
              tooltip: 'Refresh',
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'back':
                  _goBack();
                  break;
                case 'forward':
                  _goForward();
                  break;
                case 'refresh':
                  _refresh();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'back',
                child: Row(
                  children: [
                    Icon(Icons.arrow_back),
                    SizedBox(width: 8),
                    Text('Go Back'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'forward',
                child: Row(
                  children: [
                    Icon(Icons.arrow_forward),
                    SizedBox(width: 8),
                    Text('Go Forward'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('Refresh'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // Show desktop message or WebView
          if (!isWebViewSupported)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.open_in_browser,
                    size: 64,
                    color: Colors.blue[600],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Opening in Browser',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'The website will open in your default browser for better performance on this platform.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _launchInBrowser,
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Open in Browser'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (hasError)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load page',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      errorMessage.isNotEmpty ? errorMessage : 'Please check your internet connection and try again.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (isWebViewSupported)
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              initialOptions: InAppWebViewGroupOptions(
                crossPlatform: InAppWebViewOptions(
                  javaScriptEnabled: true,
                  useShouldOverrideUrlLoading: true,
                ),
              ),
              onWebViewCreated: (ctrl) {
                controller = ctrl;
              },
              onLoadStart: (ctrl, url) {
                setState(() {
                  isLoading = true;
                  hasError = false;
                });
              },
              onLoadStop: (ctrl, url) async {
                // Remove website header/menu for Barisal, Dhaka, Rajshahi, Sylhet, Mymensingh, eboardresults, and pre-select board/result type if needed
                if (widget.url.toLowerCase().contains('barisal') || widget.url.toLowerCase().contains('dhaka') || widget.url.toLowerCase().contains('rajshahi') || widget.url.toLowerCase().contains('sylhet') || widget.url.toLowerCase().contains('mymensingh') || widget.url.toLowerCase().contains('eboardresults')) {
                  String js = """
                      (function retryHeaderHide(attempts) {
// Mymensingh board UI tweaks
// Center and bold heading, set font size
var info = document.querySelector('div.info');
if (info) {
  info.style.float = 'none';
  info.style.border = 'none';
  info.style.borderLeft = 'none';
  info.style.marginLeft = '10px';
  info.style.marginRight = '';
  info.style.marginTop = '40px';
  info.style.width = '265px';
  info.style.textAlign = 'left';
}
var h3 = info ? info.querySelector('h3') : null;
if (h3) {
  h3.style.textAlign = 'left';
  h3.style.fontWeight = 'bold';
  h3.style.fontSize = '25px';
  h3.style.border = 'none';
  h3.style.paddingLeft = '10';
}
// Add margin under Find button
var findButton = document.getElementById('find_button');
if (findButton) {
  findButton.style.padding = '';
  findButton.style.marginBottom = '10px';
}
// Remove 'Institute Wise Result Sheet' link
var instLinks = Array.from(document.querySelectorAll('a'));
instLinks.forEach(function(a) {
  if (a.innerText && a.innerText.match(/Institute Wise Result Sheet/i)) {
    a.style.setProperty('display', 'none', 'important');
  }
});
// Mymensingh header
var mymensinghHeader = document.getElementById('head');
if (mymensinghHeader) mymensinghHeader.style.setProperty('display', 'none', 'important');

// Remove copyright div for Mymensingh Board
var copyrightDivs = Array.from(document.querySelectorAll('div'));
copyrightDivs.forEach(function(div) {
  if (div.innerText && div.innerText.match(/Mymensingh Board\.?/i)) {
    div.style.setProperty('display', 'none', 'important');
  }
});
                        // Barisal header
                        var barisalHeaders = document.querySelectorAll('div.px-4.py-3.bg-indigo-700.text-indigo-50.text-xl.text-center.flex.justify-center.items-center');
                        barisalHeaders.forEach(function(h) {
                          h.style.setProperty('display', 'none', 'important');
                        });
                        // Dhaka header
                        var dhakaHeader = document.getElementById('main-header2');
                        if (dhakaHeader) dhakaHeader.style.setProperty('display', 'none', 'important');
                        // Mymensingh header
                        var mymensinghHeader = document.getElementById('head');
                        if (mymensinghHeader) mymensinghHeader.style.setProperty('display', 'none', 'important');
                        // Eboardresults menu (and similar)
                        var menu = document.querySelector('aside.book-menu');
                        if (menu) menu.style.setProperty('display', 'none', 'important');
                        // Eboardresults header
                        var bookHeader = document.querySelector('header.book-header');
                        if (bookHeader) bookHeader.style.setProperty('display', 'none', 'important');
                        // Panel heading section
                        var panelHeading = document.querySelector('div.panel-heading');
                        if (panelHeading) panelHeading.style.setProperty('display', 'none', 'important');
                        // Pre-select board in dropdown if needed
                        var boardSelect = document.getElementById('board');
                        if (boardSelect && window.__forceBoard && boardSelect.value !== window.__forceBoard) {
                          boardSelect.value = window.__forceBoard;
                          var event = new Event('change', { bubbles: true });
                          boardSelect.dispatchEvent(event);
                        }
                        // Pre-select result type as Individual Result (value='1') for all boards
                        var resultTypeSelect = document.getElementById('result_type');
                        if (resultTypeSelect && resultTypeSelect.value !== '1') {
                          resultTypeSelect.value = '1';
                          var event2 = new Event('change', { bubbles: true });
                          resultTypeSelect.dispatchEvent(event2);
                        }
                        // Remove share buttons
                        var shareButtons = document.querySelector('div.share-buttons');
                        if (shareButtons) shareButtons.style.setProperty('display', 'none', 'important');
                        // Remove copyright div for Mymensingh Board
                        // Remove header section for Cumilla Board
// Inject CSS to hide all .header elements
document.head.appendChild(style);


// Remove logo for Comilla board
                        var copyrightDivs = Array.from(document.querySelectorAll('div'));
                        copyrightDivs.forEach(function(div) {
                          if (div.innerText && div.innerText.match(/Mymensingh Board\.?/i)) {
                            div.style.setProperty('display', 'none', 'important');
                          }
                        });
                        // ...existing code...
                        // Remove 'Institute Wise Result Sheet' link
                        var instLinks = Array.from(document.querySelectorAll('a'));
                        instLinks.forEach(function(a) {
                          if (a.innerText && a.innerText.match(/Institute Wise Result Sheet/i)) {
                            a.style.setProperty('display', 'none', 'important');
                          }
                        });
                        // Remove book-footer/footer
                        var bookFooter = document.querySelector('footer.book-footer');
                        if (bookFooter) bookFooter.style.setProperty('display', 'none', 'important');
                        var footer = document.querySelector('footer');
                        if (footer) footer.style.setProperty('display', 'none', 'important');
                        // Top-center .info, but left-align the heading with the table fields
                        var info = document.querySelector('div.info');
                        if (info) {
                          info.style.float = 'none';
                          info.style.border = 'none';
                          info.style.borderLeft = 'none';
                          info.style.marginLeft = '10px';
                          info.style.marginRight = '';
                          info.style.marginTop = '40px';
                          info.style.width = '265px';
                          info.style.textAlign = 'left';
                        }
                        var h3 = info ? info.querySelector('h3') : null;
                        if (h3) {
                          h3.style.textAlign = 'center';
                          h3.style.fontWeight = 'bold';
                          h3.style.fontSize = '25px';
                          h3.style.border = 'none';
                          h3.style.paddingLeft = '0';
                        }
                        var tableform = document.querySelector('table.tableform');
                        if (tableform) {
                          tableform.style.border = 'none';
                          tableform.style.borderStyle = 'none';
                          tableform.style.borderWidth = '0';
                          tableform.style.boxShadow = 'none';
                          tableform.style.margin = '0 auto';
                        }
                        // Add bottom padding to the Find button
                        var findButton = document.getElementById('find_button');
                        if (findButton) {
                          findButton.style.padding = '';
                          findButton.style.marginBottom = '10px';
                        }
                        // Remove flexbox centering from body if present
                        var body = document.body;
                        if (body) {
                          body.style.display = '';
                          body.style.justifyContent = '';
                          body.style.alignItems = '';
                          body.style.minHeight = '';
                        }
                        // Retry if not hidden/set yet and attempts remain
                        if ((barisalHeaders.length > 0 && barisalHeaders[0].offsetHeight > 0) || (dhakaHeader && dhakaHeader.offsetHeight > 0) || (mymensinghHeader && mymensinghHeader.offsetHeight > 0) || (menu && menu.offsetHeight > 0) || (bookHeader && bookHeader.offsetHeight > 0) || (panelHeading && panelHeading.offsetHeight > 0) || (boardSelect && window.__forceBoard && boardSelect.value !== window.__forceBoard) || (resultTypeSelect && resultTypeSelect.value !== '1') || (shareButtons && shareButtons.offsetHeight > 0) || (bookFooter && bookFooter.offsetHeight > 0) || (footer && footer.offsetHeight > 0)) {
                          if (attempts < 10) {
                            setTimeout(function() { retryHeaderHide(attempts + 1); }, 200);
                          }
                        }
                      })(0);
                    """;
                  // Set window.__forceBoard if needed
                  if (widget.forceBoard != null && widget.forceBoard!.isNotEmpty) {
                    await controller?.evaluateJavascript(source: "window.__forceBoard = '" + widget.forceBoard! + "';");
                  }
                  await controller?.evaluateJavascript(source: js);
                  setState(() {
                    isLoading = false;
                  });
                } else {
                  setState(() {
                    isLoading = false;
                  });
                }
              },
              onLoadError: (ctrl, url, code, message) {
                setState(() {
                  isLoading = false;
                  hasError = true;
                  errorMessage = message;
                });
              },
              onProgressChanged: (ctrl, progress) {
                // Do not set isLoading = false here; handled in onLoadStop after JS injection
              },
            ),
          if (isLoading)
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please wait while we load the page',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border(
            top: BorderSide(color: Colors.grey[300]!),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _goBack,
              tooltip: 'Back',
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: _goForward,
              tooltip: 'Forward',
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
              tooltip: 'Refresh',
            ),
            IconButton(
              icon: const Icon(Icons.home),
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              tooltip: 'Home',
            ),
          ],
        ),
      ),
    );
  }
}
