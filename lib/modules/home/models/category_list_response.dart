import 'dart:convert';

import 'package:e_commerce_2/modules/home/models/product_category.dart';

CategoryListResponse campusReponseFromJson(String str) => CategoryListResponse.fromJson(json.decode(str));
String campusReponseToJson(CategoryListResponse data) => json.encode(data.toJson());
class CategoryListResponse {
  CategoryListResponse({
    List<ProductCategory>? data,}){
    _data = data;
  }

  CategoryListResponse.fromJson(dynamic json) {
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(ProductCategory.fromJson(v));
      });
    }
  }
  List<ProductCategory>? _data;
  CategoryListResponse copyWith({  String? status,
    String? message,
    List<ProductCategory>? data,
  }) => CategoryListResponse(
    data: data ?? _data,
  );
  List<ProductCategory>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}