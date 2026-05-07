import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Create a global instance of FlutterSecureStorage
final FlutterSecureStorage secureStorage = FlutterSecureStorage();

class SecureStorageExample extends StatefulWidget {
  const SecureStorageExample({super.key});

  @override
  State<SecureStorageExample> createState() => _SecureStorageExampleState();
}

class _SecureStorageExampleState extends State<SecureStorageExample> {
  String? _storedToken;

  // Save token securely
  Future<void> saveToken(String token) async {
     secureStorage.write(key: 'user_token', value: token);
    print('Token saved securely');
  }

  // Read token securely
  Future<void> readToken() async {
    String? token = await secureStorage.read(key: 'user_token');
    setState(() {
      _storedToken = token;
    });
    print('Token read securely: $token');
  }

  // Delete token securely (optional)
  Future<void> deleteToken() async {
    await secureStorage.delete(key: 'user_token');
    setState(() {
      _storedToken = null;
    });
    print('Token deleted');
  }


  @override
  void initState() {
    super.initState();
    readToken();
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Secure Storage Example')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                // Example token to store
                saveToken('example_secure_token_12345');
              },
              child: Text('Save Token Securely'),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: readToken,
              child: Text('Read Token Securely'),
            ),
             SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: deleteToken,
              child: Text('Delete Token Securely'),
            ),
            SizedBox(height: 20),
            Text(
              _storedToken == null
                  ? 'No token stored'
                  : 'Stored token: $_storedToken',
            ),
          ],
        ),
      ),
    );
  }
}
