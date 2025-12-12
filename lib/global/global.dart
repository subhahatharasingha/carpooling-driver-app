import 'dart:async';
import 'dart:ui';

// import 'package:assets_audio_player/assets_audio_player.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:just_audio/just_audio.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:geolocator/geolocator.dart';
import '../models/driver_data.dart';
import '../models/user_model.dart';

final FirebaseAuth fAuth = FirebaseAuth.instance;
User? currentFirebaseUser;

StreamSubscription<Position>? streamSubscriptionPosition;
StreamSubscription<Position>? streamSubscriptionDriverLivePosition;
final audioPlayer = AudioPlayer();

Position? driverCurrentPosition;
DriverData onlineDriverData = DriverData();
String? driverVehicleType = "";
String DriverDestinationLocation = "";
String userDropOffLocation = "";
String titleStarsRating = "Good";
bool isDriverActive = false;
String statusText ="Now offline";
Color buttonColor = Colors.grey;