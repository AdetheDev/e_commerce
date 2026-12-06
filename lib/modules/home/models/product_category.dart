import 'dart:convert';

List<ProductCategory> categoryFromJson(String str) => List<ProductCategory>.from(json.decode(str).map((x) => ProductCategory.fromJson(x)));

String categoryToJson(List<ProductCategory> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ProductCategory {
  ProductCategory({
    String? slug,
    String? name,
    String? url,}){
    _slug = slug;
    _name = name;
    _url = url;
  }

  ProductCategory.fromJson(dynamic json) {
    _slug = json['slug'];
    _name = json['name'];
    _url = json['url'];
  }
  String? _slug;
  String? _name;
  String? _url;
  ProductCategory copyWith({  String? slug,
    String? name,
    String? url,
  }) => ProductCategory(  slug: slug ?? _slug,
    name: name ?? _name,
    url: url ?? _url,
  );
  String? get slug => _slug;
  String? get name => _name;
  String? get url => _url;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['slug'] = _slug;
    map['name'] = _name;
    map['url'] = _url;
    return map;
  }

}