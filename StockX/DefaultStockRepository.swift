//
//  DefaultStockRepository.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation
import StockXCore

public struct DefaultStockRepository: StockRepository {
    
    public init() {}
    
    public func getInitialStocks() -> [StockSymbol] {
        return [
            StockSymbol(id: "AAPL", name: "Apple Inc.", description: String(localized: "symbol.AAPL.description", defaultValue: "Designs, manufactures, and markets smartphones, personal computers, tablets, wearables, and accessories worldwide.", bundle: .main), currentPrice: 175.50),
            StockSymbol(id: "MSFT", name: "Microsoft Corporation", description: String(localized: "symbol.MSFT.description", defaultValue: "Develops, licenses, and supports software, services, devices, and solutions worldwide.", bundle: .main), currentPrice: 415.20),
            StockSymbol(id: "NVDA", name: "NVIDIA Corporation", description: String(localized: "symbol.NVDA.description", defaultValue: "Provides graphics, and compute and networking solutions in the United States, Taiwan, China, and internationally.", bundle: .main), currentPrice: 900.00),
            StockSymbol(id: "GOOGL", name: "Alphabet Inc.", description: String(localized: "symbol.GOOGL.description", defaultValue: "Offers various products and platforms in the United States, Europe, the Middle East, Africa, the Asia-Pacific, Canada, and Latin America.", bundle: .main), currentPrice: 140.10),
            StockSymbol(id: "AMZN", name: "Amazon.com, Inc.", description: String(localized: "symbol.AMZN.description", defaultValue: "Engages in the retail sale of consumer products and subscriptions through online and physical stores in North America and internationally.", bundle: .main), currentPrice: 178.22),
            StockSymbol(id: "META", name: "Meta Platforms, Inc.", description: String(localized: "symbol.META.description", defaultValue: "Develops products that enable people to connect and share with friends and family through mobile devices, personal computers, virtual reality headsets, and wearables.", bundle: .main), currentPrice: 505.44),
            StockSymbol(id: "TSLA", name: "Tesla, Inc.", description: String(localized: "symbol.TSLA.description", defaultValue: "Designs, develops, manufactures, leases, and sells electric vehicles, and energy generation and storage systems.", bundle: .main), currentPrice: 171.05),
            StockSymbol(id: "BRK.B", name: "Berkshire Hathaway Inc.", description: String(localized: "symbol.BRK.B.description", defaultValue: "Engages in the insurance, freight rail transportation, and utility businesses worldwide.", bundle: .main), currentPrice: 412.33),
            StockSymbol(id: "LLY", name: "Eli Lilly and Company", description: String(localized: "symbol.LLY.description", defaultValue: "Discovers, develops, and markets human pharmaceuticals worldwide.", bundle: .main), currentPrice: 778.00),
            StockSymbol(id: "AVGO", name: "Broadcom Inc.", description: String(localized: "symbol.AVGO.description", defaultValue: "Designs, develops, and supplies various semiconductor devices with a focus on complex digital and mixed signal complementary metal oxide semiconductor based devices.", bundle: .main), currentPrice: 1320.50),
            StockSymbol(id: "V", name: "Visa Inc.", description: String(localized: "symbol.V.description", defaultValue: "Operates as a payments technology company worldwide.", bundle: .main), currentPrice: 282.11),
            StockSymbol(id: "JPM", name: "JPMorgan Chase & Co.", description: String(localized: "symbol.JPM.description", defaultValue: "Operates as a financial services company worldwide.", bundle: .main), currentPrice: 198.45),
            StockSymbol(id: "UNH", name: "UnitedHealth Group Incorporated", description: String(localized: "symbol.UNH.description", defaultValue: "Operates as a diversified health care company in the United States.", bundle: .main), currentPrice: 450.60),
            StockSymbol(id: "MA", name: "Mastercard Incorporated", description: String(localized: "symbol.MA.description", defaultValue: "A technology company, provides transaction processing and other payment-related products and services in the United States and internationally.", bundle: .main), currentPrice: 476.32),
            StockSymbol(id: "PG", name: "The Procter & Gamble Company", description: String(localized: "symbol.PG.description", defaultValue: "Provides branded consumer packaged goods to consumers in North and Latin America, Europe, the Asia Pacific, Greater China, India, the Middle East, and Africa.", bundle: .main), currentPrice: 156.78),
            StockSymbol(id: "JNJ", name: "Johnson & Johnson", description: String(localized: "symbol.JNJ.description", defaultValue: "Researches, develops, manufactures, and sells various products in the healthcare field worldwide.", bundle: .main), currentPrice: 152.44),
            StockSymbol(id: "HD", name: "The Home Depot, Inc.", description: String(localized: "symbol.HD.description", defaultValue: "Operates as a home improvement retailer.", bundle: .main), currentPrice: 380.20),
            StockSymbol(id: "MRK", name: "Merck & Co., Inc.", description: String(localized: "symbol.MRK.description", defaultValue: "Operates as a healthcare company worldwide.", bundle: .main), currentPrice: 128.90),
            StockSymbol(id: "COST", name: "Costco Wholesale Corporation", description: String(localized: "symbol.COST.description", defaultValue: "Engages in the operation of membership warehouses in the United States, Puerto Rico, Canada, the United Kingdom, Mexico, Japan, Korea, Australia, Spain, France, Iceland, New Zealand, and Sweden.", bundle: .main), currentPrice: 730.00),
            StockSymbol(id: "ABBV", name: "AbbVie Inc.", description: String(localized: "symbol.ABBV.description", defaultValue: "Discovers, develops, manufactures, and sells pharmaceuticals worldwide.", bundle: .main), currentPrice: 165.40),
            StockSymbol(id: "CRM", name: "Salesforce, Inc.", description: String(localized: "symbol.CRM.description", defaultValue: "Provides customer relationship management technology that brings companies and customers together worldwide.", bundle: .main), currentPrice: 302.50),
            StockSymbol(id: "AMD", name: "Advanced Micro Devices, Inc.", description: String(localized: "symbol.AMD.description", defaultValue: "Operates as a semiconductor company worldwide.", bundle: .main), currentPrice: 162.00),
            StockSymbol(id: "NFLX", name: "Netflix, Inc.", description: String(localized: "symbol.NFLX.description", defaultValue: "Provides entertainment services. It offers TV series, documentaries, feature films, and mobile games across various genres and languages.", bundle: .main), currentPrice: 620.10),
            StockSymbol(id: "PEP", name: "PepsiCo, Inc.", description: String(localized: "symbol.PEP.description", defaultValue: "Manufactures, markets, distributes, and sells various beverages and convenient foods worldwide.", bundle: .main), currentPrice: 172.50),
            StockSymbol(id: "KO", name: "The Coca-Cola Company", description: String(localized: "symbol.KO.description", defaultValue: "A beverage company, manufactures, markets, and sells various nonalcoholic beverages worldwide.", bundle: .main), currentPrice: 58.75)
        ]
    }
}
