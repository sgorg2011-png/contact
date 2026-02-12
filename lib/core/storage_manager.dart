import 'dart:convert';
import 'dart:io';
import 'package:contact/core/model/contact_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;

class ContactStorage {
  static const String _key = 'contacts_list';


  static Future<void> saveContacts(List<ContactModel> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      contacts.map((c) => c.toJson()).toList(),
    );
    await prefs.setString(_key, encodedData);
  }
  static Future<List<ContactModel>> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_key);

    if (encodedData == null) return [];

    final List<dynamic> decodedData = jsonDecode(encodedData);
    return decodedData.map((item) => ContactModel.fromJson(item)).toList();
  }


  static Future<File> saveImagePermanently(File imageFile) async {
    final directory = await getApplicationDocumentsDirectory();
    final name = p.basename(imageFile.path);
    final imagePath = '${directory.path}/$name';


    return imageFile.copy(imagePath);
  }
}
