class VehicleData {
  static const Map<String, List<String>> brandModels = {
    // Japanese Brands
    'Toyota': ['Corolla', 'Camry', 'RAV4', 'Land Cruiser', 'Prius', 'Hilux', 'Yaris', 'Prado'],
    'Honda': ['Civic', 'Accord', 'CR-V', 'HR-V', 'Pilot', 'City'],
    'Nissan': ['Altima', 'Sentra', 'Rogue', 'Patrol', 'Sunny', 'Kicks'],
    'Mazda': ['Mazda3', 'Mazda6', 'CX-5', 'CX-9', 'CX-30'],
    'Subaru': ['Outback', 'Forester', 'Crosstrek', 'Impreza', 'WRX'],
    'Mitsubishi': ['Outlander', 'Pajero', 'Lancer', 'Triton', 'Mirage'],
    'Suzuki': ['Swift', 'Vitara', 'Jimny', 'Alto', 'Baleno'],
    
    // Korean Brands
    'Kia': ['Sportage', 'Sorento', 'Cerato', 'Rio', 'Optima', 'Picanto', 'Carnival'],
    'Hyundai': ['Tucson', 'Santa Fe', 'Elantra', 'Sonata', 'Accent', 'Creta', 'Palisade'],
    
    // Chinese Brands
    'BYD': ['Atto 3', 'Dolphin', 'Seal', 'Tang', 'Han', 'Song'],
    'Chery': ['Tiggo 4 Pro', 'Tiggo 7 Pro', 'Tiggo 8 Pro', 'Arrizo 6 Pro'],
    'Changan': ['Alsvin', 'Oshan X7', 'CS35 Plus', 'CS85', 'UNI-T', 'UNI-K'],
    'MG': ['MG HS', 'MG ZS', 'MG 5', 'MG 4 EV', 'MG 3', 'MG RX5', 'MG One'],
    'Jaecoo': ['J7', 'J8'],
  };

  static const Map<String, String> brandDomains = {
    'Toyota': 'toyota.com',
    'Honda': 'honda.com',
    'Nissan': 'nissanusa.com',
    'Mazda': 'mazda.com',
    'Subaru': 'subaru.com',
    'Mitsubishi': 'mitsubishicars.com',
    'Suzuki': 'globalsuzuki.com',
    
    'Kia': 'kia.com',
    'Hyundai': 'hyundai.com',
    
    'BYD': 'byd.com',
    'Chery': 'cheryinternational.com',
    'Changan': 'changan.com.cn', // Note: Domain might not have clearbit logo always, but we handle errors
    'MG': 'mgmotor.eu',
    'Jaecoo': 'jaecooglobal.com',
  };
}
