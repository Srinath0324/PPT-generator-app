import 'package:equatable/equatable.dart';

class PptRequestModel extends Equatable {
  final String topic;
  final String? extraInfoSource;
  final String email;
  final String accessId;
  final String? template;
  final String? language;
  final int? slideCount;
  final bool? aiImages;
  final bool? imageForEachSlide;
  final bool? googleImage;
  final bool? googleText;
  final String? model;
  final String? presentationFor;
  final WatermarkModel? watermark;
  
  const PptRequestModel({
    required this.topic,
    this.extraInfoSource,
    required this.email,
    required this.accessId,
    this.template,
    this.language,
    this.slideCount,
    this.aiImages,
    this.imageForEachSlide,
    this.googleImage,
    this.googleText,
    this.model,
    this.presentationFor,
    this.watermark,
  });
  
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'topic': topic,
      'email': email,
      'accessId': accessId,
    };
    
    if (extraInfoSource != null) json['extraInfoSource'] = extraInfoSource;
    if (template != null) json['template'] = template;
    if (language != null) json['language'] = language;
    if (slideCount != null) json['slideCount'] = slideCount;
    if (aiImages != null) json['aiImages'] = aiImages;
    if (imageForEachSlide != null) json['imageForEachSlide'] = imageForEachSlide;
    if (googleImage != null) json['googleImage'] = googleImage;
    if (googleText != null) json['googleText'] = googleText;
    if (model != null) json['model'] = model;
    if (presentationFor != null) json['presentationFor'] = presentationFor;
    if (watermark != null) json['watermark'] = watermark!.toJson();
    
    return json;
  }
  
  @override
  List<Object?> get props => [
        topic,
        extraInfoSource,
        email,
        accessId,
        template,
        language,
        slideCount,
        aiImages,
        imageForEachSlide,
        googleImage,
        googleText,
        model,
        presentationFor,
        watermark,
      ];
}

class WatermarkModel extends Equatable {
  final String width;
  final String height;
  final String brandURL;
  final String position;
  
  const WatermarkModel({
    required this.width,
    required this.height,
    required this.brandURL,
    required this.position,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'brandURL': brandURL,
      'position': position,
    };
  }
  
  @override
  List<Object?> get props => [width, height, brandURL, position];
}
