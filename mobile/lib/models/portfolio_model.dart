class HoldingModel {
  final int id;
  final int cryptoId;
  final String coingeckoId;
  final String symbol;
  final String name;
  final String? imageUrl;
  final double quantity;
  final double averageBuyPrice;
  final double currentPrice;
  final double currentValue;
  final double investedValue;
  final double profitLoss;
  final double profitLossPercentage;
  final double allocationPercentage;

  const HoldingModel({
    required this.id,
    required this.cryptoId,
    required this.coingeckoId,
    required this.symbol,
    required this.name,
    this.imageUrl,
    required this.quantity,
    required this.averageBuyPrice,
    required this.currentPrice,
    required this.currentValue,
    required this.investedValue,
    required this.profitLoss,
    required this.profitLossPercentage,
    required this.allocationPercentage,
  });

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      id: (json['id'] as num).toInt(),
      cryptoId: (json['cryptoId'] as num).toInt(),
      coingeckoId: json['coingeckoId'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      averageBuyPrice: (json['averageBuyPrice'] as num?)?.toDouble() ?? 0,
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0,
      investedValue: (json['investedValue'] as num?)?.toDouble() ?? 0,
      profitLoss: (json['profitLoss'] as num?)?.toDouble() ?? 0,
      profitLossPercentage: (json['profitLossPercentage'] as num?)?.toDouble() ?? 0,
      allocationPercentage: (json['allocationPercentage'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PortfolioModel {
  final int id;
  final String name;
  final String? description;
  final double cashBalance;
  final double initialBalance;
  final double holdingsValue;
  final double totalValue;
  final double totalProfitLoss;
  final double totalProfitLossPercentage;
  final List<HoldingModel> holdings;

  const PortfolioModel({
    required this.id,
    required this.name,
    this.description,
    required this.cashBalance,
    required this.initialBalance,
    required this.holdingsValue,
    required this.totalValue,
    required this.totalProfitLoss,
    required this.totalProfitLossPercentage,
    required this.holdings,
  });

  factory PortfolioModel.fromJson(Map<String, dynamic> json) {
    final holdingsList = (json['holdings'] as List<dynamic>? ?? [])
        .map((e) => HoldingModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return PortfolioModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      cashBalance: (json['cashBalance'] as num?)?.toDouble() ?? 0,
      initialBalance: (json['initialBalance'] as num?)?.toDouble() ?? 0,
      holdingsValue: (json['holdingsValue'] as num?)?.toDouble() ?? 0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
      totalProfitLoss: (json['totalProfitLoss'] as num?)?.toDouble() ?? 0,
      totalProfitLossPercentage: (json['totalProfitLossPercentage'] as num?)?.toDouble() ?? 0,
      holdings: holdingsList,
    );
  }
}

class AllocationItem {
  final String label;
  final String symbol;
  final double value;
  final double percentage;

  const AllocationItem({
    required this.label,
    required this.symbol,
    required this.value,
    required this.percentage,
  });

  factory AllocationItem.fromJson(Map<String, dynamic> json) {
    return AllocationItem(
      label: json['label'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PortfolioStatsModel {
  final int portfolioId;
  final String portfolioName;
  final double cashBalance;
  final double initialBalance;
  final double holdingsValue;
  final double totalValue;
  final double totalProfitLoss;
  final double totalProfitLossPercentage;
  final int totalTransactions;
  final int distinctAssetsCount;
  final HoldingModel? bestPerformer;
  final HoldingModel? worstPerformer;
  final List<AllocationItem> allocations;

  const PortfolioStatsModel({
    required this.portfolioId,
    required this.portfolioName,
    required this.cashBalance,
    required this.initialBalance,
    required this.holdingsValue,
    required this.totalValue,
    required this.totalProfitLoss,
    required this.totalProfitLossPercentage,
    required this.totalTransactions,
    required this.distinctAssetsCount,
    this.bestPerformer,
    this.worstPerformer,
    required this.allocations,
  });

  factory PortfolioStatsModel.fromJson(Map<String, dynamic> json) {
    return PortfolioStatsModel(
      portfolioId: (json['portfolioId'] as num).toInt(),
      portfolioName: json['portfolioName'] as String? ?? '',
      cashBalance: (json['cashBalance'] as num?)?.toDouble() ?? 0,
      initialBalance: (json['initialBalance'] as num?)?.toDouble() ?? 0,
      holdingsValue: (json['holdingsValue'] as num?)?.toDouble() ?? 0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
      totalProfitLoss: (json['totalProfitLoss'] as num?)?.toDouble() ?? 0,
      totalProfitLossPercentage: (json['totalProfitLossPercentage'] as num?)?.toDouble() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      distinctAssetsCount: (json['distinctAssetsCount'] as num?)?.toInt() ?? 0,
      bestPerformer: json['bestPerformer'] != null
          ? HoldingModel.fromJson(json['bestPerformer'] as Map<String, dynamic>)
          : null,
      worstPerformer: json['worstPerformer'] != null
          ? HoldingModel.fromJson(json['worstPerformer'] as Map<String, dynamic>)
          : null,
      allocations: (json['allocations'] as List<dynamic>? ?? [])
          .map((e) => AllocationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
