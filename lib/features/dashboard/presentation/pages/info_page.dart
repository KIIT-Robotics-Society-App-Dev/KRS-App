import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  static const _bugReportUrl =
      'https://docs.google.com/forms/d/e/1FAIpQLScbqnmkvkbJbjwgATx8eEiKumtITa9wQbzYZuG0PsGKkfbEUQ/viewform?usp=dialog';

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      await ToastHelper.show('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 5),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          child: AppBar(
            automaticallyImplyLeading: false,
            title: const Text(
              'About Us',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Made with ',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Icon(Icons.favorite, color: Colors.redAccent, size: 16),
              Text(
                ' by KRS App Dev Team',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: const Text(
              ' © Copyright@2025 | KRS',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          color: Colors.white10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 10,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                CircleAvatar(
                  radius: width * 0.15,
                  backgroundImage: const AssetImage('assets/logo.png'),
                  backgroundColor: Colors.transparent,
                ),
                const SizedBox(height: 25),
                const Text(
                  'KIIT Robotics Society',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                const Text(
                  "A fusion of minds where creativity meets code,\n"
                  "KRS paves innovations' road.",
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                _buildInfoCard(
                  width: width,
                  icon: Icons.email,
                  label: 'robotics.society@kiit.ac.in',
                  onTap: () => _launchUrl('mailto:robotics.society@kiit.ac.in'),
                ),
                const SizedBox(height: 10),
                _buildInfoCard(
                  width: width,
                  icon: Icons.location_on,
                  label:
                      '12, KIIT Campus 6 Rd, Chandaka Industrial Estate, Patia, Bhubaneswar, Odisha 751024',
                  onTap:
                      () => _launchUrl(
                        'https://www.google.com/maps/place/KIIT+Robotics+Society/@20.355509,85.820066,17z/data=!4m6!3m5!1s0x3a1908c555555555:0x35232e5ac74b6dc3!8m2!3d20.3555094!4d85.8200663!16s%2Fg%2F11sfg889nd?hl=en&entry=ttu&g_ep=EgoyMDI1MDYxNi4wIKXMDSoASAFQAw%3D%3D',
                      ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Follow us on',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 20,
                  children: [
                    IconButton(
                      icon: const FaIcon(
                        FontAwesomeIcons.facebookF,
                        color: AppColors.gold,
                      ),
                      onPressed:
                          () => _launchUrl(
                            'https://www.facebook.com/share/15JkdWEtz5/',
                          ),
                    ),
                    IconButton(
                      icon: const FaIcon(
                        FontAwesomeIcons.instagram,
                        color: AppColors.gold,
                      ),
                      onPressed:
                          () => _launchUrl(
                            'https://www.instagram.com/kiit_robotics.society?igsh=bnFhM3EzMWg1YW1u',
                          ),
                    ),
                    IconButton(
                      icon: const FaIcon(
                        FontAwesomeIcons.youtube,
                        color: AppColors.gold,
                      ),
                      onPressed:
                          () => _launchUrl(
                            'https://www.youtube.com/c/KIITROBOTICSSOCIETY',
                          ),
                    ),
                    IconButton(
                      icon: const FaIcon(
                        FontAwesomeIcons.linkedinIn,
                        color: AppColors.gold,
                      ),
                      onPressed:
                          () => _launchUrl(
                            'https://www.linkedin.com/company/kiit-robotics-society-bbsr',
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Found a bug?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ElevatedButton.icon(
                        onPressed: () => _launchUrl(_bugReportUrl),
                        icon: const Icon(Icons.bug_report, color: Colors.black),
                        label: const Text('Report Bug'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required double width,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: ListTile(
          leading: Icon(icon, color: AppColors.gold),
          title: Text(
            label,
            style: TextStyle(color: AppColors.gold, fontSize: width * 0.04),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
