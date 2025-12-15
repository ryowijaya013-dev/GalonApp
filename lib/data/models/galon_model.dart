class GalonModel {
  final String id;
  final String name;
  final String image;
  final int price;
  final String description;

  GalonModel({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
  });

  factory GalonModel.fromJson(Map<String, dynamic> json) {
    return GalonModel(
      id: json['id']?.toString() ?? '0',
      name: json['nama'] ?? 'Galon Tanpa Nama',
      image: json['gambar'] ?? 'https://via.placeholder.com/150',
      price: int.tryParse(json['harga']?.toString() ?? '0') ?? 0,
      description: json['deskripsi'] ?? 'Tidak ada deskripsi',
    );
  }
}
