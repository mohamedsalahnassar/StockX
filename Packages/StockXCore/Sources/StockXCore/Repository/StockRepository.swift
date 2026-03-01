//
//  StockRepository.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation

public protocol StockRepository: Sendable {
    func getInitialStocks() -> [StockSymbol]
}

public struct DefaultStockRepository: StockRepository {
    
    public init() {}
    
    public func getInitialStocks() -> [StockSymbol] {
        return [
            StockSymbol(id: "AAPL", name: "Apple Inc.", description: "Designs, manufactures, and markets smartphones, personal computers, tablets, wearables, and accessories worldwide.", currentPrice: 175.50),
            StockSymbol(id: "MSFT", name: "Microsoft Corporation", description: "Develops, licenses, and supports software, services, devices, and solutions worldwide.", currentPrice: 415.20),
            StockSymbol(id: "NVDA", name: "NVIDIA Corporation", description: "Provides graphics, and compute and networking solutions in the United States, Taiwan, China, and internationally.", currentPrice: 900.00),
            StockSymbol(id: "GOOGL", name: "Alphabet Inc.", description: "Offers various products and platforms in the United States, Europe, the Middle East, Africa, the Asia-Pacific, Canada, and Latin America.", currentPrice: 140.10),
            StockSymbol(id: "AMZN", name: "Amazon.com, Inc.", description: "Engages in the retail sale of consumer products and subscriptions through online and physical stores in North America and internationally.", currentPrice: 178.22),
            StockSymbol(id: "META", name: "Meta Platforms, Inc.", description: "Develops products that enable people to connect and share with friends and family through mobile devices, personal computers, virtual reality headsets, and wearables.", currentPrice: 505.44),
            StockSymbol(id: "TSLA", name: "Tesla, Inc.", description: "Designs, develops, manufactures, leases, and sells electric vehicles, and energy generation and storage systems.", currentPrice: 171.05),
            StockSymbol(id: "BRK.B", name: "Berkshire Hathaway Inc.", description: "Engages in the insurance, freight rail transportation, and utility businesses worldwide.", currentPrice: 412.33),
            StockSymbol(id: "LLY", name: "Eli Lilly and Company", description: "Discovers, develops, and markets human pharmaceuticals worldwide.", currentPrice: 778.00),
            StockSymbol(id: "AVGO", name: "Broadcom Inc.", description: "Designs, develops, and supplies various semiconductor devices with a focus on complex digital and mixed signal complementary metal oxide semiconductor based devices.", currentPrice: 1320.50),
            StockSymbol(id: "V", name: "Visa Inc.", description: "Operates as a payments technology company worldwide.", currentPrice: 282.11),
            StockSymbol(id: "JPM", name: "JPMorgan Chase & Co.", description: "Operates as a financial services company worldwide.", currentPrice: 198.45),
            StockSymbol(id: "UNH", name: "UnitedHealth Group Incorporated", description: "Operates as a diversified health care company in the United States.", currentPrice: 450.60),
            StockSymbol(id: "MA", name: "Mastercard Incorporated", description: "A technology company, provides transaction processing and other payment-related products and services in the United States and internationally.", currentPrice: 476.32),
            StockSymbol(id: "PG", name: "The Procter & Gamble Company", description: "Provides branded consumer packaged goods to consumers in North and Latin America, Europe, the Asia Pacific, Greater China, India, the Middle East, and Africa.", currentPrice: 156.78),
            StockSymbol(id: "JNJ", name: "Johnson & Johnson", description: "Researches, develops, manufactures, and sells various products in the healthcare field worldwide.", currentPrice: 152.44),
            StockSymbol(id: "HD", name: "The Home Depot, Inc.", description: "Operates as a home improvement retailer.", currentPrice: 380.20),
            StockSymbol(id: "MRK", name: "Merck & Co., Inc.", description: "Operates as a healthcare company worldwide.", currentPrice: 128.90),
            StockSymbol(id: "COST", name: "Costco Wholesale Corporation", description: "Engages in the operation of membership warehouses in the United States, Puerto Rico, Canada, the United Kingdom, Mexico, Japan, Korea, Australia, Spain, France, Iceland, New Zealand, and Sweden.", currentPrice: 730.00),
            StockSymbol(id: "ABBV", name: "AbbVie Inc.", description: "Discovers, develops, manufactures, and sells pharmaceuticals worldwide.", currentPrice: 165.40),
            StockSymbol(id: "CRM", name: "Salesforce, Inc.", description: "Provides customer relationship management technology that brings companies and customers together worldwide.", currentPrice: 302.50),
            StockSymbol(id: "AMD", name: "Advanced Micro Devices, Inc.", description: "Operates as a semiconductor company worldwide.", currentPrice: 162.00),
            StockSymbol(id: "NFLX", name: "Netflix, Inc.", description: "Provides entertainment services. It offers TV series, documentaries, feature films, and mobile games across various genres and languages.", currentPrice: 620.10),
            StockSymbol(id: "PEP", name: "PepsiCo, Inc.", description: "Manufactures, markets, distributes, and sells various beverages and convenient foods worldwide.", currentPrice: 172.50),
            StockSymbol(id: "KO", name: "The Coca-Cola Company", description: "A beverage company, manufactures, markets, and sells various nonalcoholic beverages worldwide.", currentPrice: 58.75)
        ]
    }
}