import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddFoodScreen extends StatefulWidget {
  @override
  _AddFoodScreenState createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final foodController = TextEditingController();
  final quantityController = TextEditingController();
  final expiryController = TextEditingController();

  File? _image;
  final picker = ImagePicker();

  // 📍 Get location
  Future<Position> getLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  // 📷 Pick Image
  Future<void> pickImage() async {
    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // ☁ Upload Image
  Future<String?> uploadImage(File image) async {
    try {
      String cloudName = "ddrvyciqy";
      String uploadPreset = "upload_image";

      var url = Uri.parse(
          "https://api.cloudinary.com/v1_1/$cloudName/image/upload");

      var request = http.MultipartRequest("POST", url);

      request.fields['upload_preset'] = uploadPreset;
      request.fields['cloud_name'] = cloudName; // 🔥 IMPORTANT

      request.files.add(
        await http.MultipartFile.fromPath('file', image.path),
      );

      print("🚀 Sending image to Cloudinary...");

      var response = await request.send();
      var res = await http.Response.fromStream(response);

      print("STATUS: ${response.statusCode}");
      print("BODY: ${res.body}");

      if (response.statusCode == 200) {
        var data = jsonDecode(res.body);
        return data['secure_url'];
      } else {
        return null;
      }
    } catch (e) {
      print("ERROR: $e");
      return null;
    }
  }
  // 🍱 Add food
  void addFood() async {
    if (foodController.text.isEmpty ||
        quantityController.text.isEmpty ||
        expiryController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Please fill all fields")));
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;

      Position pos = await getLocation();

      // 🔥 Upload image if exists
      String? imageUrl;

      if (_image != null) {
        imageUrl = await uploadImage(_image!);
        print("IMAGE URL: $imageUrl"); // 👈 ADD THIS
      } else {
        print("NO IMAGE SELECTED"); // 👈 ADD THIS
      }

      await FirebaseFirestore.instance.collection('donations').add({
        'foodName': foodController.text.trim(),
        'quantity': quantityController.text.trim(),
        'expiry': expiryController.text.trim(),
        'imageUrl': imageUrl, // 🔥 NEW
        'lat': pos.latitude,
        'lng': pos.longitude,
        'donorId': user!.uid,
        'status': 'posted',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🔔 Notification (optional)
      await FirebaseFirestore.instance.collection('notifications').add({
        'title': 'New Food Available 🍱',
        'message': '${foodController.text} - ${quantityController.text}',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🎁 Reward points
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'points': FieldValue.increment(10),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.white),
              SizedBox(width: 10),
              Text("Food Added +10 points 🎉"),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      // 🧹 Clear fields
      foodController.clear();
      quantityController.clear();
      expiryController.clear();

      setState(() {
        _image = null;
      });

    } catch (e) {
      print("ERROR: $e");

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error adding food")));
    }
  }

  // 🎨 TextField
  Widget buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Food"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add Surplus Food 🍱",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),

              buildTextField(foodController, "Food Name"),
              buildTextField(quantityController, "Quantity"),
              buildTextField(expiryController, "Expiry Time"),

              SizedBox(height: 10),

              // 📷 Upload Button
              ElevatedButton(
                onPressed: pickImage,
                child: Text("Upload Image 📷"),
              ),

              SizedBox(height: 10),

              // 🖼 Preview
              if (_image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    _image!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

              SizedBox(height: 30),

              Center(
                child: ElevatedButton(
                  onPressed: addFood,
                  child: Text("Add Food"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}