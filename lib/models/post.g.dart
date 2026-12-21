// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostModelAdapter extends TypeAdapter<PostModel> {
  @override
  final int typeId = 1;

  @override
  PostModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      timestamp: fields[2] as DateTime,
      image: (fields[3] as List).cast<String>(),
      location: fields[4] as String,
      caption: fields[5] as String,
      emojis: (fields[6] as Map).cast<String, dynamic>(),
      totalReactions: fields[7] as int,
      name: fields[8] as String,
      handler: fields[9] as String,
      profilePicUrl: fields[10] as String,
      bio: fields[11] as String,
      latitude: fields[12] as double?,
      longitude: fields[13] as double?,
      takenAt: fields[14] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PostModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.image)
      ..writeByte(4)
      ..write(obj.location)
      ..writeByte(5)
      ..write(obj.caption)
      ..writeByte(6)
      ..write(obj.emojis)
      ..writeByte(7)
      ..write(obj.totalReactions)
      ..writeByte(8)
      ..write(obj.name)
      ..writeByte(9)
      ..write(obj.handler)
      ..writeByte(10)
      ..write(obj.profilePicUrl)
      ..writeByte(11)
      ..write(obj.bio)
      ..writeByte(12)
      ..write(obj.latitude)
      ..writeByte(13)
      ..write(obj.longitude)
      ..writeByte(14)
      ..write(obj.takenAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
