class WasteDetail {
  final String binColor;
  final String binColorHex;
  final String binName;
  final String binIcon;
  final String decomposition;
  final List<String> recommendations;
  final String carbonImpact;
  final bool isRecyclable;
  final String description;

  WasteDetail({
    required this.binColor,
    required this.binColorHex,
    required this.binName,
    required this.binIcon,
    required this.decomposition,
    required this.recommendations,
    required this.carbonImpact,
    required this.isRecyclable,
    required this.description,
  });

  factory WasteDetail.fromJson(Map<String, dynamic> json) {
    List<String> tips = [];
    if (json['recycling_tips'] != null) {
      tips = List<String>.from(json['recycling_tips']);
    } else if (json['recommendations'] != null) {
      tips = List<String>.from(json['recommendations']);
    }

    final bColor = json['bin_name'] ?? json['bin_color'] ?? 'Tempat Sampah';
    final bHex = json['bin_color']?.toString().startsWith('#') == true
        ? json['bin_color']
        : (json['bin_color_hex'] ?? '#10b981');

    return WasteDetail(
      binColor: bColor.toString(),
      binColorHex: bHex.toString(),
      binName: (json['bin_name'] ?? bColor).toString(),
      binIcon: (json['bin_icon'] ?? json['icon'] ?? '🗑️').toString(),
      decomposition: (json['degradation_time'] ?? json['decomposition'] ?? '-').toString(),
      recommendations: tips,
      carbonImpact: (json['carbon_impact'] ?? '-').toString(),
      isRecyclable: json['is_recyclable'] ?? true,
      description: (json['description'] ?? '').toString(),
    );
  }
}

class PredictionResult {
  final bool success;
  final String filename;
  final String className;
  final double confidence;
  final double confidencePercentage;
  final double processingTimeMs;
  final String modelType;
  final WasteDetail wasteDetail;
  final Map<String, double> probabilities;
  final DateTime timestamp;
  final int? userId;
  final String? username;

  PredictionResult({
    required this.success,
    required this.filename,
    required this.className,
    required this.confidence,
    required this.confidencePercentage,
    required this.processingTimeMs,
    required this.modelType,
    required this.wasteDetail,
    required this.probabilities,
    required this.timestamp,
    this.userId,
    this.username,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    Map<String, double> probs = {};
    if (json['all_predictions'] != null && json['all_predictions'] is List) {
      for (var item in json['all_predictions']) {
        if (item is Map) {
          final name = item['class_name']?.toString() ?? '';
          final prob = (item['probability'] as num?)?.toDouble() ?? 0.0;
          if (name.isNotEmpty) probs[name] = prob;
        }
      }
    } else if (json['probabilities'] != null && json['probabilities'] is Map) {
      (json['probabilities'] as Map<String, dynamic>).forEach((key, value) {
        if (value is num) probs[key] = value.toDouble();
      });
    }

    final rawConfidence = (json['confidence'] as num?)?.toDouble() ?? 0.0;
    
    double confPercent = rawConfidence * 100;
    final rawConfPerc = json['confidence_percentage'];
    if (rawConfPerc is num) {
      confPercent = rawConfPerc.toDouble();
    } else if (rawConfPerc is String) {
      final clean = rawConfPerc.replaceAll('%', '').trim();
      confPercent = double.tryParse(clean) ?? (rawConfidence * 100);
    }

    final detailRaw = json['details'] ?? json['waste_detail'] ?? {};
    final Map<String, dynamic> detailMap = detailRaw is Map
        ? Map<String, dynamic>.from(detailRaw)
        : <String, dynamic>{};

    return PredictionResult(
      success: json['success'] ?? true,
      filename: (json['filename'] ?? 'waste.jpg').toString(),
      className: (json['predicted_class'] ?? json['class_name'] ?? 'Unknown').toString(),
      confidence: rawConfidence,
      confidencePercentage: confPercent,
      processingTimeMs: (json['processing_time_ms'] as num?)?.toDouble() ?? 0.0,
      modelType: (json['model_type'] ?? 'keras_h5').toString(),
      wasteDetail: WasteDetail.fromJson(detailMap),
      probabilities: probs,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      userId: json['user_id'] is num ? (json['user_id'] as num).toInt() : null,
      username: json['username']?.toString(),
    );
  }
}

class HistoryItem {
  final int id;
  final String filename;
  final String className;
  final double confidence;
  final double confidencePercentage;
  final String timestamp;
  final String binColor;
  final int? userId;
  final String? username;
  final WasteDetail? details;

  HistoryItem({
    required this.id,
    required this.filename,
    required this.className,
    required this.confidence,
    required this.confidencePercentage,
    required this.timestamp,
    required this.binColor,
    this.userId,
    this.username,
    this.details,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    final rawConfidence = (json['confidence'] as num?)?.toDouble() ?? 0.0;
    
    double confPercent = rawConfidence * 100;
    final rawConfPerc = json['confidence_percentage'];
    if (rawConfPerc is num) {
      confPercent = rawConfPerc.toDouble();
    } else if (rawConfPerc is String) {
      final clean = rawConfPerc.replaceAll('%', '').trim();
      confPercent = double.tryParse(clean) ?? (rawConfidence * 100);
    }

    WasteDetail? detail;
    if (json['details'] != null && json['details'] is Map) {
      detail = WasteDetail.fromJson(Map<String, dynamic>.from(json['details']));
    }

    return HistoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      filename: (json['filename'] ?? '').toString(),
      className: (json['predicted_class'] ?? json['class_name'] ?? 'Unknown').toString(),
      confidence: rawConfidence,
      confidencePercentage: confPercent,
      timestamp: (json['created_at'] ?? json['timestamp'] ?? '').toString(),
      binColor: detail?.binName ?? detail?.binColor ?? json['bin_color']?.toString() ?? '',
      userId: json['user_id'] is num ? (json['user_id'] as num).toInt() : null,
      username: json['username']?.toString(),
      details: detail,
    );
  }
}
