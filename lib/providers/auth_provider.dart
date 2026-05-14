import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodafone_chat_cs/services/vodafone_api.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _phoneNumber;
  String? _firstName;
  String? _lastName;
  String? _tariffPlan;
  bool _isLoading = false;
  String? _errorMessage;

  String? get token => _token;
  String? get phoneNumber => _phoneNumber;
  String? get firstName => _firstName;
  String? get lastName => _lastName;
  String? get tariffPlan => _tariffPlan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _token != null;

  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await VodafoneApi.login(phone, password);
      final profile = await VodafoneApi.getUserProfile(token, phone);
      final tariff = await VodafoneApi.getTariff(token);
      
      _token = token;
      _phoneNumber = phone;
      _firstName = profile['firstName'];
      _lastName = profile['lastName'];
      _tariffPlan = tariff;
      
      // حفظ البيانات
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('phone', phone);
      await prefs.setString('firstName', _firstName!);
      await prefs.setString('lastName', _lastName!);
      await prefs.setString('tariff', tariff);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _phoneNumber = null;
    _firstName = null;
    _lastName = null;
    _tariffPlan = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    notifyListeners();
  }

  Future<void> loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _phoneNumber = prefs.getString('phone');
    _firstName = prefs.getString('firstName');
    _lastName = prefs.getString('lastName');
    _tariffPlan = prefs.getString('tariff');
    notifyListeners();
  }
}
