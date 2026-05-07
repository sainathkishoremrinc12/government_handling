import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/util/color_constant.dart';

class Demopage extends StatefulWidget {
  const Demopage({super.key});

  @override
  State<Demopage> createState() => _DemopageState();
}

class _DemopageState extends State<Demopage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: InkWell(
          onTap: () {
            print("jkjdsfhbhjbvjhsbvjhb");
          },
          child: Container(
            height: 55,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColor.fillColor.withAlpha(20),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                'Login',
                style: Styles.textStyleLarge(
                  context,
                  color: AppColor.fillColor,
                ),
                textScaler: TextScaler.linear(1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
