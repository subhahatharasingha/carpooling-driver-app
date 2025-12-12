import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:flutter_geofire/flutter_geofire.dart';

// Local imports
import '../assistants/assistant_methods.dart';
import '../assistants/black_theme_google_map.dart';
import '../global/global.dart';
import '../infoHandler/app_info.dart';
import '../main.dart';
import '../push_notifications/push_notification_system.dart';
import '../splashScreen/splash_screen.dart';
import '../mainScreen/Search_destinations_screen.dart';

class HomeTabPage extends StatefulWidget {
  const HomeTabPage({Key? key}) : super(key: key);

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  GoogleMapController? newGoogleMapController;
  final Completer<GoogleMapController> _controllerGoogleMap = Completer<GoogleMapController>();

  static final CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  LocationPermission? _locationPermission;

  String statusText = "Go Online";  //By default driver is offline
  Color buttonColor = Colors.grey;
  bool isDriverActive = false;
  bool openNavigationDrawer = true;

  TextEditingController destinationTextEditingController = TextEditingController();

  checkIfLocationPermissionAllowed() async {
    _locationPermission = await Geolocator.requestPermission();
    if (_locationPermission == LocationPermission.denied) {
      _locationPermission = await Geolocator.requestPermission();
    }
  }

  locateDriverPosition() async {
    Position cPosition = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    driverCurrentPosition = cPosition;

    LatLng latLngPosition = LatLng(driverCurrentPosition!.latitude, driverCurrentPosition!.longitude);
    CameraPosition cameraPosition = CameraPosition(target: latLngPosition, zoom: 14);
    newGoogleMapController!.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));

    String humanReadableAddress = await AssistantMethods.searchAddressForGeographicCoOrdinates(driverCurrentPosition!, context);
    print("Driver address: $humanReadableAddress");

    AssistantMethods.readDriverRatings(context);
    AssistantMethods.readScheduledRideKeys(context);
  }

  readCurrentDriverInformation() async {
    currentFirebaseUser = fAuth.currentUser;

    await FirebaseDatabase.instance.ref()
        .child("drivers")
        .child(currentFirebaseUser!.uid)
        .once()
        .then((DatabaseEvent snap) {
      if (snap.snapshot.value != null) {
        final snapData = snap.snapshot.value as Map;
        onlineDriverData.id = snapData["id"];
        onlineDriverData.name = snapData["name"];
        onlineDriverData.phone = snapData["phone"];
        onlineDriverData.email = snapData["email"];
        onlineDriverData.car_color = snapData["car_details"]["car_color"];
        onlineDriverData.car_model = snapData["car_details"]["car_model"];
        onlineDriverData.car_number = snapData["car_details"]["car_number"];
        driverVehicleType = snapData["car_details"]["type"];
      }
    });

    PushNotificationSystem pushNotificationSystem = PushNotificationSystem();
    pushNotificationSystem.initializeCloudMessaging(context);
    pushNotificationSystem.generateAndGetToken();

    AssistantMethods.readScheduledRideKeys(context);
  }

  @override
  void initState() {
    super.initState();
    checkIfLocationPermissionAllowed();
    readCurrentDriverInformation();
    AssistantMethods.readDriverEarnings(context);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          mapType: MapType.normal,
          myLocationEnabled: true,
          initialCameraPosition: _kGooglePlex,
          onMapCreated: (GoogleMapController controller) {
            _controllerGoogleMap.complete(controller);
            newGoogleMapController = controller;
            blackThemeGoogleMap(newGoogleMapController);
            locateDriverPosition();
          },
        ),
        statusText != "Now Online"
            ? Container(
                height: MediaQuery.of(context).size.height,
                width: double.infinity,
                color: Colors.black87,
              )
            : Container(),
        Positioned(
          top: statusText != "Now Online"
              ? MediaQuery.of(context).size.height * 0.46
              : 25,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 18),
            child: Column(
              children: [
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () async {
                    var responseFromSearchScreen = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (c) => SearchDestinationsScreen()),
                    );
                    if (responseFromSearchScreen == "obtainedDropoff") {
                      setState(() {
                        openNavigationDrawer = false;
                      });
                    }
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.add_location_alt_outlined, color: Colors.grey),
                      const SizedBox(width: 12.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Provider.of<AppInfoc>(context).userDropOffLocation != null
                                ? Provider.of<AppInfoc>(context).userDropOffLocation!.locationName!
                                : "Where are you going?",
                            style: const TextStyle(color: Color.fromARGB(255, 219, 136, 12), fontSize: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (!isDriverActive) {
                          if (Provider.of<AppInfoc>(context, listen: false).userDropOffLocation != null) {
                            driverIsOnlineNow();
                            updateDriversLocationAtRealTime();
                            setState(() {
                              statusText = "Now Online";
                              isDriverActive = true;
                              buttonColor = Colors.transparent;
                            });
                            Fluttertoast.showToast(msg: "You are Online Now");
                          } else {
                            Fluttertoast.showToast(msg: "Please select destination location");
                          }
                        } else {
                          driverIsOfflineNow();
                          setState(() {
                            statusText = "Go Online";
                            isDriverActive = false;
                            buttonColor = Colors.grey;
                          });
                          Fluttertoast.showToast(msg: "You are Offline Now");
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: statusText != "Now Online"
                          ? Text(
                              statusText,
                              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.white),
                            )
                          : const Icon(Icons.phonelink_ring, color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  driverIsOnlineNow() async {
    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    driverCurrentPosition = pos;

    Geofire.initialize("activeDrivers");
    Geofire.setLocation(
      currentFirebaseUser!.uid,
      driverCurrentPosition!.latitude,
      driverCurrentPosition!.longitude,
    );

    var driverDestinationLocation = Provider.of<AppInfoc>(context, listen: false).DriverDestinationLocation;

    Map<String, dynamic> driverDestinationLocationMap = {
      "latitude": driverDestinationLocation!.locationLatitude.toString(),
      "longitude": driverDestinationLocation!.locationLongitude.toString(),
    };

    Map driverDirectionInformationMap = {
      "destination": driverDestinationLocationMap,
      "destinationAddress": driverDestinationLocation.locationName,
    };

    DatabaseReference ref1 = FirebaseDatabase.instance.ref()
        .child("drivers")
        .child(currentFirebaseUser!.uid)
        .child("destination");

    DatabaseReference ref = FirebaseDatabase.instance.ref()
        .child("drivers")
        .child(currentFirebaseUser!.uid)
        .child("newRideStatus");

    ref.set("idle");
    ref1.set(driverDirectionInformationMap);

    ref.onValue.listen((event) {});
  }

  updateDriversLocationAtRealTime() {
    streamSubscriptionPosition = Geolocator.getPositionStream().listen((Position position) {
      driverCurrentPosition = position;
      if (isDriverActive) {
        Geofire.setLocation(
          currentFirebaseUser!.uid,
          driverCurrentPosition!.latitude,
          driverCurrentPosition!.longitude,
        );
      }

      LatLng latLng = LatLng(driverCurrentPosition!.latitude, driverCurrentPosition!.longitude);
      newGoogleMapController!.animateCamera(CameraUpdate.newLatLng(latLng));
    });
  }

  driverIsOfflineNow() {
    Geofire.removeLocation(currentFirebaseUser!.uid);

    DatabaseReference ref = FirebaseDatabase.instance.ref()
        .child("drivers")
        .child(currentFirebaseUser!.uid)
        .child("newRideStatus");

    DatabaseReference ref1 = FirebaseDatabase.instance.ref()
        .child("drivers")
        .child(currentFirebaseUser!.uid)
        .child("destination");

    ref.onDisconnect();
    ref.remove();
    ref1.onDisconnect();
    ref1.remove();

    Future.delayed(const Duration(milliseconds: 2000), () {
      MyApp.restartApp(context);
    });
  }
}
