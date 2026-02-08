import 'package:flutter/material.dart';
import 'package:shoes_app/component/colors.dart';
// unused importlarni olib tashladim.

// - categoriya
class Category extends StatelessWidget {
  final String title;
  final Color titleColor;
  final Color color;
  // final void Function()? onPressed;

  const Category({
    super.key,
    required this.title,
    required this.titleColor,
    required this.color,
    // required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final sizeH = MediaQuery.of(context).size.height;
    final sizeW = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(right: sizeW * 0.1),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shadowColor: Colors.black,
          overlayColor: Colors.grey,
          backgroundColor: color,
        ),
        onPressed: () {},
        child: Text(
          title,
          style: TextStyle(
            color: titleColor,
            fontSize: sizeH * 0.02,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// categoriya listi
List<Category> categoryList = [
  Category(title: 'All', color: AppColors.black, titleColor: Colors.white),
  Category(title: 'Air Max', color: AppColors.grey, titleColor: Colors.black),
  Category(title: 'Presto', color: AppColors.grey, titleColor: Colors.black),
  Category(title: 'Huarache', color: AppColors.grey, titleColor: Colors.black),
];

// Icon
class Iconic extends StatelessWidget {
  final void Function()? onPressed;
  final Icon icon;

  const Iconic({super.key, required this.onPressed, required this.icon});

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: onPressed, icon: icon);
  }
}

// Card text
class SubTextCard extends StatelessWidget {
  final String subTitle;

  const SubTextCard({super.key, required this.subTitle});

  @override
  Widget build(BuildContext context) {
    return Text(
      "\$ $subTitle",
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w300,
      ),
    );
  }
}

class TextCard extends StatelessWidget {
  final String text;

  const TextCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),
    );
  }
}

// Card

class CardShoes extends StatelessWidget {
  final String text;
  final String subTitle;
  final Color color;
  final String imagePath;
  final void Function()? onTap;
  final double transformRotate;
  final double height;
  final double width;
  final double bottom;
  final double right;
  final String? nikePath;

  const CardShoes({
    super.key,
    required this.sizeH,
    required this.sizeW,
    required this.text,
    required this.subTitle,
    required this.color,
    required this.imagePath,
    required this.onTap,
    this.nikePath,
    this.transformRotate = -0.5,
    this.width = 0.60,
    this.height = 0.25,
    this.bottom = 40,
    this.right = -60,
  });

  final double sizeH;
  final double sizeW;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: sizeH * 0.38,
        width: sizeW * 0.5,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: TextCard(text: text),
                    subtitle: SubTextCard(subTitle: subTitle),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: const SizedBox(
                      height: 180,
                      width: 2,
                      child: ColoredBox(color: Colors.white38),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: right,
              bottom: bottom,
              child: Transform.rotate(
                angle: transformRotate,
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  height: sizeH * height,
                  width: sizeW * width,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: CircleAvatar(
                backgroundColor: AppColors.white,
                child: SizedBox(
                  height: 25,
                    width: 30,
                    child: Image.asset("assets/logo/logo-nike.png")),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// Sized Box
class Sized extends StatelessWidget {
  final double? height;
  final double? width;
  const Sized({
    super.key,
    this.height,
    this.width
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height, width: width);
  }
}
