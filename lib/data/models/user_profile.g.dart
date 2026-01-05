// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      userId: fields[15] as String,
      name: fields[0] as String,
      age: fields[1] as int,
      sleepHours: fields[2] as double,
      weightKg: fields[3] as double,
      heightCm: fields[4] as double,
      allergies: (fields[5] as List).cast<String>(),
      weakPoints: (fields[6] as List).cast<String>(),
      languageCode: fields[7] as String,
      createdAt: fields[8] as DateTime,
      hp: fields[9] == null ? 50.0 : fields[9] as double,
      maxHp: fields[10] == null ? 50.0 : fields[10] as double,
      xp: fields[11] == null ? 0.0 : fields[11] as double,
      level: fields[12] == null ? 1 : fields[12] as int,
      gold: fields[13] == null ? 0.0 : fields[13] as double,
      classType: fields[14] as String,
      profilePicturePath: fields[16] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.age)
      ..writeByte(2)
      ..write(obj.sleepHours)
      ..writeByte(3)
      ..write(obj.weightKg)
      ..writeByte(4)
      ..write(obj.heightCm)
      ..writeByte(5)
      ..write(obj.allergies)
      ..writeByte(6)
      ..write(obj.weakPoints)
      ..writeByte(7)
      ..write(obj.languageCode)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.hp)
      ..writeByte(10)
      ..write(obj.maxHp)
      ..writeByte(11)
      ..write(obj.xp)
      ..writeByte(12)
      ..write(obj.level)
      ..writeByte(13)
      ..write(obj.gold)
      ..writeByte(14)
      ..write(obj.classType)
      ..writeByte(15)
      ..write(obj.userId)
      ..writeByte(16)
      ..write(obj.profilePicturePath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
