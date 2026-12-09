class SigninResponse {
  SigninResponse({
    String? accessToken,
    String? refreshToken,
    num? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? gender,
    String? image,}){
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _id = id;
    _username = username;
    _email = email;
    _firstName = firstName;
    _lastName = lastName;
    _gender = gender;
    _image = image;
  }

  SigninResponse.fromJson(dynamic json) {
    _accessToken = json['accessToken'];
    _refreshToken = json['refreshToken'];
    _id = json['id'];
    _username = json['username'];
    _email = json['email'];
    _firstName = json['firstName'];
    _lastName = json['lastName'];
    _gender = json['gender'];
    _image = json['image'];
  }
  String? _accessToken;
  String? _refreshToken;
  num? _id;
  String? _username;
  String? _email;
  String? _firstName;
  String? _lastName;
  String? _gender;
  String? _image;
  SigninResponse copyWith({  String? accessToken,
    String? refreshToken,
    num? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? gender,
    String? image,
  }) => SigninResponse(  accessToken: accessToken ?? _accessToken,
    refreshToken: refreshToken ?? _refreshToken,
    id: id ?? _id,
    username: username ?? _username,
    email: email ?? _email,
    firstName: firstName ?? _firstName,
    lastName: lastName ?? _lastName,
    gender: gender ?? _gender,
    image: image ?? _image,
  );
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  num? get id => _id;
  String? get username => _username;
  String? get email => _email;
  String? get firstName => _firstName;
  String? get lastName => _lastName;
  String? get gender => _gender;
  String? get image => _image;


  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['accessToken'] = _accessToken;
    map['refreshToken'] = _refreshToken;
    map['id'] = _id;
    map['username'] = _username;
    map['email'] = _email;
    map['firstName'] = _firstName;
    map['lastName'] = _lastName;
    map['gender'] = _gender;
    map['image'] = _image;
    return map;
  }

}