
import 'package:flutter/material.dart';
import '../../core/api/api_exception.dart';
import '../models/shoe_model.dart';

// Local Assets
const _redShoes = "assets/images/red_shoes.png";
const _whiteShoes = "assets/images/white_shoes.png";
const _blueWhiteShoes = "assets/images/blue_white_shoes.png";
const _blackShoes = "assets/images/black_shoes.png";
const _yellowShoes = "assets/images/yellow_shoes.png";
const _lightShoes = "assets/images/light_shoes.png";
const _greenShoes = "assets/images/green_shoes.png";
const _magicShoes = "assets/images/magic_shoes.png";
const _newShoes = "assets/images/new_shoes.png";
const _lightBlueShoes = "assets/images/lightBlue.png";

class ShoeService {
  // Mock data with 20+ items
  final List<Map<String, dynamic>> _mockShoes = [
    // --- Running ---
    {
      "id": "1",
      "name": "Nike Air Max 270",
      "brand": "Nike",
      "price": 149.99,
      "category": "Running",
      "description": "Nike's first lifestyle Air Max brings you style, comfort and big attitude.",
      "imageUrl": _redShoes,
      "images": [_redShoes, _redShoes, _redShoes, _redShoes],
      "isFavorite": false
    },
    {
      "id": "3",
      "name": "Nike Air Zoom Pegasus",
      "brand": "Nike",
      "price": 129.99,
      "category": "Running",
      "description": "Take your running to new heights with the Nike Air Zoom Pegasus 39.",
      "imageUrl": _blueWhiteShoes,
      "images": [_blueWhiteShoes, _blueWhiteShoes, _blueWhiteShoes, _blueWhiteShoes],
      "isFavorite": false
    },
    {
      "id": "4",
      "name": "Nike React Infinity",
      "brand": "Nike",
      "price": 159.99,
      "category": "Running",
      "description": "The Nike React Infinity Run Flyknit 3 offers a soft, stable feel.",
      "imageUrl": _blackShoes,
      "images": [_blackShoes, _blackShoes, _blackShoes, _blackShoes],
      "isFavorite": false
    },
    {
      "id": "6",
      "name": "Nike Free Run 5.0",
      "brand": "Nike",
      "price": 99.99,
      "category": "Running",
      "description": "Made with at least 20% recycled content by weight, delivers a sock-like fit.",
      "imageUrl": _lightShoes,
      "images": [_lightShoes, _lightShoes, _lightShoes, _lightShoes],
      "isFavorite": false
    },
    {
      "id": "7",
      "name": "Nike Zoom Fly 5",
      "brand": "Nike",
      "price": 160.00,
      "category": "Running",
      "description": "Bridge the gap between your weekend training run and race day.",
      "imageUrl": _greenShoes,
      "images": [_greenShoes, _greenShoes, _greenShoes, _greenShoes],
      "isFavorite": false
    },
    {
      "id": "10",
      "name": "Nike Revolution 6",
      "brand": "Nike",
      "price": 65.00,
      "category": "Running",
      "description": "Comfort is key to your running routine. We made sure your steps are cushioned.",
      "imageUrl": _lightBlueShoes,
      "images": [_lightBlueShoes, _lightBlueShoes, _lightBlueShoes, _lightBlueShoes],
      "isFavorite": false
    },
    
    // --- Lifestyle ---
    {
      "id": "2",
      "name": "Nike Air Force 1 '07",
      "brand": "Nike",
      "price": 110.00,
      "category": "Lifestyle",
      "description": "The radiance lives on in the Nike Air Force 1 '07, a b-ball icon.",
      "imageUrl": _whiteShoes,
      "images": [_whiteShoes, _whiteShoes, _whiteShoes, _whiteShoes],
      "isFavorite": true
    },
    {
      "id": "9",
      "name": "Nike Blazer Low '77",
      "brand": "Nike",
      "price": 85.00,
      "category": "Lifestyle",
      "description": "Praised by the streets for its classic simplicity and comfort.",
      "imageUrl": _newShoes,
      "images": [_newShoes, _newShoes, _newShoes, _newShoes],
      "isFavorite": false
    },
    {
      "id": "11",
      "name": "Nike Dunk Low Retro",
      "brand": "Nike",
      "price": 110.00,
      "category": "Lifestyle",
      "description": "Created for the hardwood but taken to the streets, the '80s b-ball icon returns.",
      "imageUrl": _redShoes, // Reuse red
      "images": [_redShoes, _redShoes, _redShoes, _redShoes],
      "isFavorite": false
    },
    {
      "id": "12",
      "name": "Nike Air Max 90",
      "brand": "Nike",
      "price": 130.00,
      "category": "Lifestyle",
      "description": "Nothing as fly, nothing as comfortable, nothing as proven.",
      "imageUrl": _blackShoes, // Reuse black
      "images": [_blackShoes, _blackShoes, _blackShoes, _blackShoes],
      "isFavorite": false
    },

    // --- Jordan ---
    {
      "id": "5",
      "name": "Air Jordan 1 Mid",
      "brand": "Jordan",
      "price": 125.00,
      "category": "Jordan",
      "description": "Inspired by the original AJ1, the Air Jordan 1 Mid offers fans a chance to follow in MJ's footsteps.",
      "imageUrl": _yellowShoes,
      "images": [_yellowShoes, _yellowShoes, _yellowShoes, _yellowShoes],
      "isFavorite": false
    },
    {
      "id": "13",
      "name": "Air Jordan 1 Low",
      "brand": "Jordan",
      "price": 110.00,
      "category": "Jordan",
      "description": "Always in, always fresh. The Air Jordan 1 Low sets you up with a piece of Jordan history.",
      "imageUrl": _redShoes, // Reuse red
      "images": [_redShoes, _redShoes, _redShoes, _redShoes],
      "isFavorite": false
    },
    {
      "id": "14",
      "name": "Jordan Stay Loyal 2",
      "brand": "Jordan",
      "price": 115.00,
      "category": "Jordan",
      "description": "Inspired by generations of J's, these kicks are a collage of cool.",
      "imageUrl": _blackShoes,
      "images": [_blackShoes, _blackShoes, _blackShoes, _blackShoes],
      "isFavorite": false
    },
    {
      "id": "15",
      "name": "Jordan Max Aura 4",
      "brand": "Jordan",
      "price": 125.00,
      "category": "Jordan",
      "description": "The lightweight cushioning found in this next-gen basketball shoe takes cues from its predecessors.",
      "imageUrl": _whiteShoes,
      "images": [_whiteShoes, _whiteShoes, _whiteShoes, _whiteShoes],
      "isFavorite": false
    },

    // --- Sneakers (Misc) ---
    {
      "id": "8",
      "name": "Nike SB Chron 2",
      "brand": "Nike",
      "price": 75.00,
      "category": "Sneakers",
      "description": "Flexible and breathable, the Nike SB Chron 2 is a sequel worthy of its predecessor.",
      "imageUrl": _magicShoes,
      "images": [_magicShoes, _magicShoes, _magicShoes, _magicShoes],
      "isFavorite": false
    },
    {
      "id": "16",
      "name": "Nike Court Vision",
      "brand": "Nike",
      "price": 70.00,
      "category": "Sneakers",
      "description": "So you're in love with the classic look of '80s basketball, but you've got a thing for the fast-paced culture of today's game.",
      "imageUrl": _whiteShoes,
      "images": [_whiteShoes, _whiteShoes, _whiteShoes, _whiteShoes],
      "isFavorite": false
    },
    {
      "id": "17",
      "name": "Nike Air Max SC",
      "brand": "Nike",
      "price": 85.00,
      "category": "Sneakers",
      "description": "With its easygoing lines, heritage track look and of course, visible Air cushioning.",
      "imageUrl": _lightShoes,
      "images": [_lightShoes, _lightShoes, _lightShoes, _lightShoes],
      "isFavorite": false
    },
    {
      "id": "18",
      "name": "Nike Defy All Day",
      "brand": "Nike",
      "price": 65.00,
      "category": "Sneakers",
      "description": "Face everyday challenges in the Nike Defy All Day.",
      "imageUrl": _newShoes,
      "images": [_newShoes, _newShoes, _newShoes, _newShoes],
      "isFavorite": false
    },
    {
      "id": "19",
      "name": "Nike Metcon 8",
      "brand": "Nike",
      "price": 130.00,
      "category": "Sneakers",
      "description": "You chase the clock, challenging and encouraging each other all in the name of achieving goals.",
      "imageUrl": _greenShoes,
      "images": [_greenShoes, _greenShoes, _greenShoes, _greenShoes],
      "isFavorite": false,
      "rotation": 0.0
    },
     {
      "id": "20",
      "name": "Nike Air Huarache",
      "brand": "Nike",
      "price": 125.00,
      "category": "Sneakers",
      "description": "Built to fit your foot and designed for comfort.",
      "imageUrl": _blueWhiteShoes, // Reuse
      "images": [_blueWhiteShoes, _blueWhiteShoes, _blueWhiteShoes, _blueWhiteShoes],
      "isFavorite": false
    }
  ];

  Future<List<ShoeModel>> getShoes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _mockShoes.map((json) => ShoeModel.fromJson(json)).toList();
    } catch (e) {
      throw const NetworkException(message: "Xatolik yuz berdi");
    }
  }

  Future<ShoeModel> getShoeById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final shoeData = _mockShoes.firstWhere(
        (element) => element['id'] == id,
        orElse: () => throw const NetworkException(message: "Mahsulot topilmadi"),
      );
      return ShoeModel.fromJson(shoeData);
    } catch (e) {
       throw const NetworkException(message: "Mahsulot topilmadi");
    }
  }
}
