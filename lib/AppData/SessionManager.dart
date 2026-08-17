import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  static const _keyLoggedIn = 'is_logged_in';
  static const _keyCheckedIn = 'is_checked_in';

  static const _keySavedUser = 'saved_user';
  static const _keySavedPass = 'saved_pass';

  static const _keyU_LoginID = 'u_login_id';
  static const _keyU_SaleEmp = 'u_sale_emp';
  static const _keyU_SaleEmp1 = 'u_sale_emp1';
  static const _keyU_Email = 'u_email';
  static const _keyU_Locked = 'u_locked';
  static const _keyU_MobileTiming = 'u_mobile_timing';
  static const _keyU_FOC = 'u_foc';
  static const _keyU_Comp = 'u_comp';
  static const _keyU_Wrnty = 'u_wrnty';
  static const _keyU_Dsg = 'u_dsg';
  static const _keyU_HMng = 'u_hmng';
  static const _keyU_Dept = 'u_dept';
  static const _keyFCM = 'fcm';
  static const _keyU_FCM = 'u_fcm';
  static const _keyDataBase = 'database';
  static const _keySAPCompany = 'sap_company';
  static const _keySAPUser = 'sap_user';
  static const _keySAPPass = 'sap_pass';
  static const _keySAPUrl = 'sap_url';
  static const _keyDepartmentName = 'department_name';
  static const _keyimageurl = 'image_url';
  static const _keyviewurl = 'view_url';

  static const _keyUrl = 'saved_url';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    assert(_prefs != null, 'Call SessionManager.instance.init() first');
    return _prefs!;
  }

  bool isLoggedIn() => _p.getBool(_keyLoggedIn) ?? false;
  bool isCheckedIn() => _p.getBool(_keyCheckedIn) ?? false;

  String getSavedUser() => _p.getString(_keySavedUser) ?? '';
  String getSavedPass() => _p.getString(_keySavedPass) ?? '';
  String getSavedUrl() => _p.getString(_keyUrl) ?? '';

  String getULoginId() => _p.getString(_keyU_LoginID) ?? '';
  String getUSaleEmp() => _p.getString(_keyU_SaleEmp) ?? '';
  String getUSaleEmp1() => _p.getString(_keyU_SaleEmp1) ?? '';
  String getUFOC() => _p.getString(_keyU_FOC) ?? '';
  String getUComp() => _p.getString(_keyU_Comp) ?? '';
  String getUWrnty() => _p.getString(_keyU_Wrnty) ?? '';
  String getUDsg() => _p.getString(_keyU_Dsg) ?? '';
  String getUHMng() => _p.getString(_keyU_HMng) ?? '';
  String getUDept() => _p.getString(_keyU_Dept) ?? '';
  String getFCM() => _p.getString(_keyFCM) ?? '';
  String getUFCM() => _p.getString(_keyU_FCM) ?? '';
  String getDataBase() => _p.getString(_keyDataBase) ?? '';
  String getSAPCompany() => _p.getString(_keySAPCompany) ?? '';
  String getSAPUser() => _p.getString(_keySAPUser) ?? '';
  String getSAPPass() => _p.getString(_keySAPPass) ?? '';
  String getSAPUrl() => _p.getString(_keySAPUrl) ?? '';
  String getDepartmentName() => _p.getString(_keyDepartmentName) ?? '';
  String getImageUrl() => _p.getString(_keyimageurl) ?? '';
  String getViewUrl() => _p.getString(_keyviewurl) ?? '';

  Future<void> saveCredentials(
      String user,
      String pass,
      bool remember,
      ) async {
    await _p.setString(_keySavedUser, user);
    await _p.setString(_keySavedPass, pass);
    await _p.setBool(_keyCheckedIn, remember);
  }

  Future<void> saveLoginData(Map<String, dynamic> userData) async {
    await _p.setBool(_keyLoggedIn, true);

    await _p.setString(_keyU_LoginID, userData['U_LoginID']?.toString() ?? '');

    await _p.setString(_keyU_SaleEmp, userData['U_SaleEmp']?.toString() ?? '');
    await _p.setString(_keyU_SaleEmp1, userData['U_SaleEmp1']?.toString() ?? '');
    await _p.setString(_keyU_Email, userData['U_Email']?.toString() ?? '');
    await _p.setString(_keyU_Locked, userData['U_Locked']?.toString() ?? '');
    await _p.setString(_keyU_MobileTiming, userData['U_MobileTiming']?.toString() ?? '');
    await _p.setString(_keyU_FOC, userData['U_FOC']?.toString() ?? '');
    await _p.setString(_keyU_Comp, userData['U_Comp']?.toString() ?? '');
    await _p.setString(_keyU_Wrnty, userData['U_Wrnty']?.toString() ?? '');
    await _p.setString(_keyU_Dsg, userData['U_Dsg']?.toString() ?? '');
    await _p.setString(_keyU_HMng, userData['U_HMng']?.toString() ?? '');
    await _p.setString(_keyU_Dept, userData['U_Dept']?.toString() ?? '');
    await _p.setString(_keyFCM, userData['FCM']?.toString() ?? '');
    await _p.setString(_keyU_FCM, userData['U_FCM']?.toString() ?? '');
    await _p.setString(_keyDataBase, userData['DataBase']?.toString() ?? '');
    await _p.setString(_keySAPCompany, userData['SAPCompany']?.toString() ?? '');
    await _p.setString(_keySAPUser, userData['SAPUser']?.toString() ?? '');
    await _p.setString(_keySAPPass, userData['SAPPass']?.toString() ?? '');
    await _p.setString(_keySAPUrl, userData['SAPUrl']?.toString() ?? '');
    await _p.setString(_keyDepartmentName, userData['DepartmentName']?.toString() ?? '');
    await _p.setString(_keyimageurl, userData['ImageUrl']?.toString() ?? '');
    await _p.setString(_keyviewurl, userData['ViewUrl']?.toString() ?? '');
  }

  Future<void> saveURL(String url) async {
    await _p.setString(_keyUrl, url);
  }

  Future<void> logout() async {
    await _p.clear(); // Clear all stored data on logout
  }
}
