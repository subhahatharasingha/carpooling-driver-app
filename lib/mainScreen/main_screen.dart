// import 'package:carpooling_app/tabPages/earning_tab.dart';
// import 'package:carpooling_app/tabPages/home_tab.dart';
// import 'package:carpooling_app/tabPages/profile_tab.dart';
// import 'package:carpooling_app/tabPages/ratings_tab.dart';
// import 'package:carpooling_app/tabPages/ride_tab.dart';
import 'package:car_pooling/tabPages/earning_tab.dart';
import 'package:car_pooling/tabPages/home_tab.dart';
import 'package:car_pooling/tabPages/profile_tab.dart';
import 'package:car_pooling/tabPages/ride_tab.dart';
import 'package:flutter/material.dart';


class MainScreen extends StatefulWidget
{

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin
{
  TabController? tabController;
  int selectedIndex = 0;

  onItemCLicked(int index)
  {
    setState(() {
      selectedIndex = index;
      tabController!.index = selectedIndex;
    });
  }

  @override
  bool get wantKeepAlive => true;

  void initState(){
    super.initState();

    tabController = TabController(length: 4, vsync: this);
  }
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
        body: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: tabController,
            children: const [
              HomeTabPage(),
              EarningsTabPage(),
              RideTabPage(),
              //RatingsTabPage(),
              ProfileTabPage(),
            ],
        ),
        bottomNavigationBar: BottomNavigationBar(
            items: const [
                BottomNavigationBarItem(
                   icon: Icon(Icons.home),
                   label: "Home",
                   
                ),

                BottomNavigationBarItem(
                  icon: Icon(Icons.credit_card),
                  label: "Earnings",
                ),

                BottomNavigationBarItem(
                  icon: Icon(Icons.car_rental),
                  label: "Ride",
                ),

                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: "Account",
                ),
            ],
            unselectedItemColor: Color.fromARGB(255, 246, 246, 246),
            selectedItemColor: Color.fromARGB(255, 243, 180, 33),
            backgroundColor: Color.fromARGB(254, 0, 0, 0),
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: const TextStyle(fontSize: 14),
            showUnselectedLabels: true,
            currentIndex: selectedIndex,
            onTap: onItemCLicked,
        ),
    );
  }
}
