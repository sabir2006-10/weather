// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';


class hourlyforcast extends StatelessWidget{
  final String time;
  final IconData icon;
  final String value;


  const hourlyforcast({super.key,
  required this.time,
  required this.icon,
  required this.value,
  });

  @override
  Widget build(BuildContext context){
    return Card(
                        elevation: 6,
                        child: Container(
                          width: 100,
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                          
                          ),
                          
                      
                            child: Column(
                              children: [
                                Text(time,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,                              
                                ),
                                ),
                                SizedBox(height: 8,),
                                Icon(icon,
                                size: 32),
                                SizedBox(height: 8,),
                                Text(value),
                               
                              ],
                            ),
                          ),
                        );

    
  }



}