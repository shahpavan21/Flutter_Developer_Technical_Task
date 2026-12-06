import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.imageUrl = '', this.radius = 20, this.name = ''});
  final String imageUrl;
  final double radius;
  final String name;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
      child: imageUrl.isEmpty
          ? Text(name.isNotEmpty ? name.characters.first.toUpperCase() : '?')
          : null,
    );
  }
}
