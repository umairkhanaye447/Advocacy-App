import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/MainScreens/HomeScreen/HomeScreen.dart';
import 'package:advocacy/view/MainScreens/ProfileScreen/ProfileScreen.dart';
import 'package:advocacy/view/Subscriptions/subscriptionScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    HomeScreen(),
    SubscriptionScreen(),
    Center(child: Text('')), // Placeholder for the '+' button
    Center(child: Text('Chat')),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      floatingActionButton: Container(
        height: 60,
        width: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.8, 0.3], // This creates a sharp transition at the middle
            colors: [
              colorConstants.buttonColor,
              Color.fromARGB(255, 249, 180, 100),
            ],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _currentIndex = 2;
              });
            },
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset('assets/addButton.svg'),
                Icon(Icons.add, size: 32, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Left side items
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MaterialButton(
                    minWidth: 40,
                    onPressed: () {
                      setState(() {
                        _currentIndex = 0;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/homeIcon.svg',
                          height: 24,
                          width: 24,
                          color:
                              _currentIndex == 0
                                  ? colorConstants.buttonColor
                                  : Colors.grey,
                        ),
                        Text(
                          'Home',
                          style: TextStyle(
                            color:
                                _currentIndex == 0
                                    ? colorConstants.buttonColor
                                    : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MaterialButton(
                    minWidth: 40,
                    onPressed: () {
                      setState(() {
                        _currentIndex = 1;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/subscriptionIcon.svg',
                          height: 24,
                          width: 24,
                          color:
                              _currentIndex == 1
                                  ? colorConstants.buttonColor
                                  : Colors.grey,
                        ),
                        Text(
                          'Subscribe',
                          style: TextStyle(
                            color:
                                _currentIndex == 1
                                    ? colorConstants.buttonColor
                                    : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Right side items
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MaterialButton(
                    minWidth: 40,
                    onPressed: () {
                      setState(() {
                        _currentIndex = 3;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/chatIcon.svg',
                          height: 24,
                          width: 24,
                          color:
                              _currentIndex == 3
                                  ? colorConstants.buttonColor
                                  : Colors.grey,
                        ),
                        Text(
                          'Chat',
                          style: TextStyle(
                            color:
                                _currentIndex == 3
                                    ? colorConstants.buttonColor
                                    : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MaterialButton(
                    minWidth: 40,
                    onPressed: () {
                      setState(() {
                        _currentIndex = 4;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/profileIcon.svg',
                          height: 24,
                          width: 24,
                          color:
                              _currentIndex == 4
                                  ? colorConstants.buttonColor
                                  : Colors.grey,
                        ),
                        Text(
                          'Profile',
                          style: TextStyle(
                            color:
                                _currentIndex == 4
                                    ? colorConstants.buttonColor
                                    : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
