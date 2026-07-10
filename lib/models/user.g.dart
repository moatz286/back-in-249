// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 3;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      isPrivate: fields[1] as bool,
      email: fields[2] as String,
      name: fields[3] as String,
      handler: fields[4] as String,
      bio: fields[5] as String,
      profilePicUrl: fields[6] as String,
      password: fields[7] as String,
      bookmarks: (fields[8] as List).cast<String>(),
      posts: (fields[9] as List).cast<String>(),
      followers: (fields[10] as List).cast<String>(),
      following: (fields[11] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.isPrivate)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.name)
      ..writeByte(4)
      ..write(obj.handler)
      ..writeByte(5)
      ..write(obj.bio)
      ..writeByte(6)
      ..write(obj.profilePicUrl)
      ..writeByte(7)
      ..write(obj.password)
      ..writeByte(8)
      ..write(obj.bookmarks)
      ..writeByte(9)
      ..write(obj.posts)
      ..writeByte(10)
      ..write(obj.followers)
      ..writeByte(11)
      ..write(obj.following);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
