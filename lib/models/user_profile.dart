class UserProfile {
  final String uid;
  final String? name;
  final String? email;
  final String? phone;
  final String? city;
  final String? pincode;
  final String? education;
  final String? experience;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final bool isKycVerified;
  final String? dob;
  final String? place;

  UserProfile({
    required this.uid,
    this.name,
    this.email,
    this.phone,
    this.city,
    this.pincode,
    this.education,
    this.experience,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.isKycVerified = false,
    this.dob,
    this.place,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'pincode': pincode,
      'education': education,
      'experience': experience,
      'photoUrl': photoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'isKycVerified': isKycVerified,
      'dob': dob,
      'place': place,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      city: map['city'],
      pincode: map['pincode'],
      education: map['education'],
      experience: map['experience'],
      photoUrl: map['photoUrl'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isKycVerified: map['isKycVerified'] ?? false,
      dob: map['dob'],
      place: map['place'],
    );
  }
}
