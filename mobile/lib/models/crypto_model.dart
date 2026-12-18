class CryptoModel {
  final int id;
  final String coingeckoId;
  final String symbol;
  final String name;
  final String? imageUrl;
  final double currentPrice;
  final double priceChangePercentage24h;
  final double marketCap;
  final double totalVolume;
  final double high24h;
  final double low24h;
  final int? marketCapRank;
  final bool active;
  final DateTime? lastUpdated;
  final bool isFavorite;

  const CryptoModel({
    required this.id,
    required this.coingeckoId,
    required this.symbol,
    required this.name,
    this.imageUrl,
    required this.currentPrice,
    required this.priceChangePercentage24h,
    required this.marketCap,
    required this.totalVolume,
    required this.high24h,
    required this.low24h,
    this.marketCapRank,
    required this.active,
    this.lastUpdated,
    required this.isFavorite,
  });

  factory CryptoModel.fromJson(Map<String, dynamic> json) {
    return CryptoModel(
      id: (json['id'] as num).toInt(),
      coingeckoId: json['coingeckoId'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage24h: (json['priceChangePercentage24h'] as num?)?.toDouble() ?? 0.0,
      marketCap: (json['marketCap'] as num?)?.toDouble() ?? 0.0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0.0,
      high24h: (json['high24h'] as num?)?.toDouble() ?? 0.0,
      low24h: (json['low24h'] as num?)?.toDouble() ?? 0.0,
      marketCapRank: (json['marketCapRank'] as num?)?.toInt(),
      active: json['active'] as bool? ?? true,
      lastUpdated: json['lastUpdated'] != null ? DateTime.tryParse(json['lastUpdated'].toString()) : null,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  CryptoModel copyWith({bool? isFavorite}) {
    return CryptoModel(
      id: id,
      coingeckoId: coingeckoId,
      symbol: symbol,
      name: name,
      imageUrl: imageUrl,
      currentPrice: currentPrice,
      priceChangePercentage24h: priceChangePercentage24h,
      marketCap: marketCap,
      totalVolume: totalVolume,
      high24h: high24h,
      low24h: low24h,
      marketCapRank: marketCapRank,
      active: active,
      lastUpdated: lastUpdated,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class PricePoint {
  final int timestampMs;
  final double price;

  const PricePoint({required this.timestampMs, required this.price});

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      timestampMs: (json['timestampMs'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
    );
  }
}

class CryptoChartModel {
  final int cryptoId;
  final String symbol;
  final int days;
  final String source;
  final List<PricePoint> prices;

  const CryptoChartModel({
    required this.cryptoId,
    required this.symbol,
    required this.days,
    required this.source,
    required this.prices,
  });

  factory CryptoChartModel.fromJson(Map<String, dynamic> json) {
    final list = (json['prices'] as List<dynamic>? ?? [])
        .map((e) => PricePoint.fromJson(e as Map<String, dynamic>))
        .toList();
    return CryptoChartModel(
      cryptoId: (json['cryptoId'] as num).toInt(),
      symbol: json['symbol'] as String? ?? '',
      days: (json['days'] as num?)?.toInt() ?? 7,
      source: json['source'] as String? ?? 'coingecko',
      prices: list,
    );
  }
}
