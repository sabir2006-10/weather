import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather/additionalinformation.dart';
import 'package:weather/apifile.dart';
import 'package:weather/hourlyforcast.dart' show hourlyforcast;
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weather;
  String city = 'Chennai';

  @override
  void initState() {
    super.initState();
    weather = _getCurrentWeather();
  }
IconData findsky(String currsky){
  switch(currsky){
    case 'Clouds':
      return Icons.cloud;
    case 'Rain':
      return Icons.cloudy_snowing;
    case 'Clear':
      return Icons.wb_sunny;
    default:
    return Icons.cloud;
    
  }
}
  Future<Map<String, dynamic>> _getCurrentWeather() async {
    try {
      final res = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$city,IN&appid=$openweatherAPIkey',
        ),
      );

      final data = jsonDecode(res.body);
      if (data['cod'] != '200') {
        throw 'An unexpected error occurred: ${data['message']}';
      }

      // Sunrise/Sunset
      final sunrise = DateTime.fromMillisecondsSinceEpoch(
        (data['city']['sunrise'] as int) * 1000,
        isUtc: true,
      ).toLocal();
      final sunset = DateTime.fromMillisecondsSinceEpoch(
        (data['city']['sunset'] as int) * 1000,
        isUtc: true,
      ).toLocal();

      // Filter forecast to today onwards
      final now = DateTime.now();
      data['list'] = (data['list'] as List).where((entry) {
        final entryTime = DateTime.parse(entry['dt_txt']);
        return !entryTime.isBefore(DateTime(now.year, now.month, now.day));
      }).toList();

      // First upcoming forecast
      final first = data['list'][1];
      final currentTemp = first['main']['temp'] - 273.15;
      final feelsLike = first['main']['feels_like'] - 273.15;
      final sky = first['weather'][0]['main'];
      final description = first['weather'][0]['description'];
      final humidity = first['main']['humidity'];
      final windSpeed = first['wind']['speed'];
      final rainChance = (first['pop'] * 100).toInt();
      final pressure = first['main']['pressure'];
      final currentTime = DateTime.parse(first['dt_txt']);

      return {
        'city': data['city']['name'],
        'country': data['city']['country'],
        'sunrise': sunrise,
        'sunset': sunset,
        'list': data['list'],
        'temp': currentTemp,
        'feels_like': feelsLike,
        'sky': sky,
        'description': description,
        'humidity': humidity,
        'pressure': pressure,
        'wind_speed': windSpeed,
        'rain_chance': rainChance,
        'time': currentTime,
      };
    } catch (e) {
      throw 'Something went wrong\nPlease Check Internet Connection';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WEATHER APP',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                weather = _getCurrentWeather();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: weather,
        builder: (context, datavar) {
          if (datavar.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (datavar.hasError) {
            return Center(
              child: Text(datavar.error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16)),
            );
          }

          if (!datavar.hasData) {
            return const Center(child: Text('No data available'));
          }

          final data = datavar.data!;
          final forecastList = data['list'] as List;

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main card
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 20,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '${data['temp'].toStringAsFixed(1)}°C',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Icon(
                                  Icons.cloud,
                                  size: 65,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  data['sky'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 27,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Weather Forecast',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 8,
                      itemBuilder: (context, index) {
                        final forecastData = forecastList[index];
                        final temp =
                            forecastData['main']['temp'] - 273.15;
                        final time =
                            DateTime.parse(forecastData['dt_txt']);
                        final sky =
                            forecastData['weather'][0]['main'];
                         final IconData icon=findsky(sky.toString()); 
                         print(sky.toString());
                        return hourlyforcast(
                          time: '${time.hour}:00',
                          icon: icon,
                          value: '${temp.toStringAsFixed(2)}°',
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Additional Information',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Additionalinformation(
                        icon: Icons.water_drop,
                        label: 'Humidity',
                        value: '${data['humidity']}%',
                      ),
                      Additionalinformation(
                        icon: Icons.air,
                        label: 'Wind Speed',
                        value: '${data['wind_speed']} m/s',
                      ),
                      Additionalinformation(
                        icon: Icons.beach_access,
                        label: 'Pressure',
                        value: '${data['pressure']} hPa',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
