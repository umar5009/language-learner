import CoreGraphics
import Foundation

struct MapCityStop: Identifiable, Hashable {
    let id: String
    let name: String
    let region: String
    let x: CGFloat
    let y: CGFloat
}

struct CountryMapPlan {
    let imageName: String
    let countryName: String
    let stops: [MapCityStop]
}

enum CountryMapCatalog {
    static func plan(for courseId: String) -> CountryMapPlan {
        switch courseId {
        case "spanish":
            return CountryMapPlan(imageName: "MapSpain", countryName: "Spain", stops: [
                stop("santiago", "Santiago", "Galicia", 0.22, 0.36),
                stop("bilbao", "Bilbao", "Basque Country", 0.40, 0.34),
                stop("zaragoza", "Zaragoza", "Aragon", 0.52, 0.42),
                stop("barcelona", "Barcelona", "Catalonia", 0.70, 0.40),
                stop("madrid", "Madrid", "Madrid", 0.40, 0.48),
                stop("valencia", "Valencia", "Valencia", 0.62, 0.52),
                stop("sevilla", "Sevilla", "Andalucia", 0.26, 0.58),
                stop("granada", "Granada", "Andalucia", 0.42, 0.60),
                stop("malaga", "Malaga", "Andalucia", 0.36, 0.66),
                stop("cordoba", "Cordoba", "Andalucia", 0.22, 0.54),
                stop("murcia", "Murcia", "Murcia", 0.58, 0.58)
            ])
        case "german":
            return CountryMapPlan(imageName: "MapGermany", countryName: "Germany", stops: [
                stop("hamburg", "Hamburg", "North", 0.40, 0.27),
                stop("berlin", "Berlin", "Northeast", 0.66, 0.31),
                stop("cologne", "Cologne", "Rhineland", 0.28, 0.40),
                stop("leipzig", "Leipzig", "Saxony", 0.50, 0.40),
                stop("dresden", "Dresden", "Saxony", 0.70, 0.44),
                stop("frankfurt", "Frankfurt", "Hesse", 0.36, 0.50),
                stop("nuremberg", "Nuremberg", "Bavaria", 0.56, 0.54),
                stop("stuttgart", "Stuttgart", "Southwest", 0.32, 0.62),
                stop("munich", "Munich", "Bavaria", 0.50, 0.72),
                stop("bremen", "Bremen", "North", 0.24, 0.30),
                stop("hannover", "Hannover", "Lower Saxony", 0.58, 0.36)
            ])
        case "swedish":
            return CountryMapPlan(imageName: "MapSweden", countryName: "Sweden", stops: [
                stop("malmo", "Malmo", "Skane", 0.44, 0.84),
                stop("goteborg", "Goteborg", "West Coast", 0.34, 0.76),
                stop("jonkoping", "Jonkoping", "Smaland", 0.48, 0.70),
                stop("stockholm", "Stockholm", "East Coast", 0.62, 0.62),
                stop("orebro", "Orebro", "Narke", 0.40, 0.58),
                stop("uppsala", "Uppsala", "Uppland", 0.58, 0.52),
                stop("gavle", "Gavle", "Gastrikland", 0.50, 0.44),
                stop("sundsvall", "Sundsvall", "Medelpad", 0.48, 0.34),
                stop("umea", "Umea", "Vasterbotten", 0.54, 0.22),
                stop("lulea", "Lulea", "Norrbotten", 0.34, 0.20),
                stop("kiruna", "Kiruna", "Lapland", 0.68, 0.18)
            ])
        case "french":
            return CountryMapPlan(imageName: "MapFrance", countryName: "France", stops: [
                stop("lille", "Lille", "North", 0.52, 0.24),
                stop("paris", "Paris", "Ile-de-France", 0.48, 0.34),
                stop("strasbourg", "Strasbourg", "Alsace", 0.70, 0.36),
                stop("nantes", "Nantes", "Loire", 0.28, 0.42),
                stop("lyon", "Lyon", "Auvergne-Rhone-Alpes", 0.58, 0.50),
                stop("bordeaux", "Bordeaux", "Nouvelle-Aquitaine", 0.32, 0.54),
                stop("toulouse", "Toulouse", "Occitanie", 0.40, 0.64),
                stop("marseille", "Marseille", "Provence", 0.58, 0.66),
                stop("nice", "Nice", "Cote d'Azur", 0.70, 0.62),
                stop("rennes", "Rennes", "Brittany", 0.22, 0.36),
                stop("montpellier", "Montpellier", "Occitanie", 0.48, 0.70)
            ])
        case "czech":
            return CountryMapPlan(imageName: "MapCzechia", countryName: "Czechia", stops: [
                stop("prague", "Prague", "Bohemia", 0.42, 0.38),
                stop("plzen", "Plzen", "West Bohemia", 0.30, 0.42),
                stop("liberec", "Liberec", "North Bohemia", 0.48, 0.28),
                stop("hradec", "Hradec Kralove", "East Bohemia", 0.58, 0.34),
                stop("jihlava", "Jihlava", "Vysocina", 0.46, 0.50),
                stop("budejovice", "Ceske Budejovice", "South Bohemia", 0.40, 0.58),
                stop("brno", "Brno", "Moravia", 0.60, 0.56),
                stop("olomouc", "Olomouc", "Moravia", 0.66, 0.46),
                stop("ostrava", "Ostrava", "Silesia", 0.74, 0.40)
            ])
        case "finnish":
            return CountryMapPlan(imageName: "MapFinland", countryName: "Finland", stops: [
                stop("helsinki", "Helsinki", "Uusimaa", 0.52, 0.78),
                stop("turku", "Turku", "Southwest", 0.38, 0.76),
                stop("tampere", "Tampere", "Pirkanmaa", 0.46, 0.68),
                stop("vaasa", "Vaasa", "Ostrobothnia", 0.32, 0.58),
                stop("jyvaskyla", "Jyvaskyla", "Central Finland", 0.50, 0.58),
                stop("kuopio", "Kuopio", "Savo", 0.60, 0.52),
                stop("lappeenranta", "Lappeenranta", "South Karelia", 0.66, 0.70),
                stop("oulu", "Oulu", "North Ostrobothnia", 0.48, 0.40),
                stop("rovaniemi", "Rovaniemi", "Lapland", 0.52, 0.24)
            ])
        case "japanese":
            return CountryMapPlan(imageName: "MapJapan", countryName: "Japan", stops: [
                stop("sapporo", "Sapporo", "Hokkaido", 0.42, 0.18),
                stop("sendai", "Sendai", "Tohoku", 0.58, 0.36),
                stop("tokyo", "Tokyo", "Kanto", 0.62, 0.46),
                stop("yokohama", "Yokohama", "Kanto", 0.58, 0.50),
                stop("nagoya", "Nagoya", "Chubu", 0.50, 0.54),
                stop("kyoto", "Kyoto", "Kansai", 0.46, 0.56),
                stop("osaka", "Osaka", "Kansai", 0.42, 0.58),
                stop("hiroshima", "Hiroshima", "Chugoku", 0.32, 0.60),
                stop("fukuoka", "Fukuoka", "Kyushu", 0.28, 0.72)
            ])
        case "korean":
            return CountryMapPlan(imageName: "MapKorea", countryName: "Korea", stops: [
                stop("seoul", "Seoul", "Capital", 0.42, 0.28),
                stop("incheon", "Incheon", "West", 0.34, 0.30),
                stop("suwon", "Suwon", "Gyeonggi", 0.42, 0.34),
                stop("gangneung", "Gangneung", "East Coast", 0.62, 0.32),
                stop("daejeon", "Daejeon", "Central", 0.46, 0.44),
                stop("daegu", "Daegu", "Southeast", 0.58, 0.52),
                stop("gwangju", "Gwangju", "Southwest", 0.38, 0.58),
                stop("busan", "Busan", "South Coast", 0.64, 0.62),
                stop("jeju", "Jeju", "Jeju Island", 0.48, 0.78)
            ])
        default:
            return CountryMapPlan(imageName: "MapBritain", countryName: "Britain", stops: [
                stop("edinburgh", "Edinburgh", "Scotland", 0.48, 0.28),
                stop("newcastle", "Newcastle", "North East", 0.58, 0.36),
                stop("manchester", "Manchester", "North West", 0.50, 0.42),
                stop("york", "York", "Yorkshire", 0.58, 0.42),
                stop("birmingham", "Birmingham", "Midlands", 0.52, 0.50),
                stop("cardiff", "Cardiff", "Wales", 0.42, 0.54),
                stop("oxford", "Oxford", "South East", 0.52, 0.56),
                stop("cambridge", "Cambridge", "East", 0.62, 0.54),
                stop("london", "London", "England", 0.58, 0.60),
                stop("bristol", "Bristol", "South West", 0.36, 0.62),
                stop("liverpool", "Liverpool", "North West", 0.38, 0.38)
            ])
        }
    }

    private static func stop(_ id: String, _ name: String, _ region: String, _ x: CGFloat, _ y: CGFloat) -> MapCityStop {
        MapCityStop(id: id, name: name, region: region, x: x, y: y)
    }
}
