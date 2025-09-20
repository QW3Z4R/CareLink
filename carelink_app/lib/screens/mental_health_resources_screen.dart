import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/mental_health_resources_service.dart';

class MentalHealthResourcesScreen extends StatefulWidget {
  const MentalHealthResourcesScreen({super.key});

  @override
  State<MentalHealthResourcesScreen> createState() => _MentalHealthResourcesScreenState();
}

class _MentalHealthResourcesScreenState extends State<MentalHealthResourcesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic> _resources = {};
  Map<String, List<Map<String, dynamic>>> _categorizedResources = {};
  bool _isLoading = true;
  String _userLocation = 'Loading...';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadResources();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadResources() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final resources = await MentalHealthResourcesService.instance.getLocationBasedResources();
      final categorized = await MentalHealthResourcesService.instance.getResourcesByCategory();
      
      setState(() {
        _resources = resources;
        _categorizedResources = categorized;
        _userLocation = resources['location'] ?? 'Unknown';
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading mental health resources: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mental Health Resources'),
        backgroundColor: Theme.of(context).primaryColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.emergency), text: 'Crisis'),
            Tab(icon: Icon(Icons.local_phone), text: 'Helplines'),
            Tab(icon: Icon(Icons.psychology), text: 'Therapists'),
            Tab(icon: Icon(Icons.group), text: 'Support'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildLocationHeader(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildCrisisTab(),
                      _buildHelplinesTab(),
                      _buildTherapistsTab(),
                      _buildSupportGroupsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLocationHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Row(
        children: [
          Icon(
            Icons.location_on,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Resources for: $_userLocation',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadResources,
            tooltip: 'Refresh location',
          ),
        ],
      ),
    );
  }

  Widget _buildCrisisTab() {
    final crisisIntervention = MentalHealthResourcesService.instance.getCrisisIntervention();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCrisisAlert(),
          const SizedBox(height: 24),
          _buildCrisisInterventionCard(
            crisisIntervention['immediate'],
            Icons.emergency,
          ),
          const SizedBox(height: 16),
          _buildCrisisInterventionCard(
            crisisIntervention['urgent'],
            Icons.phone,
          ),
          const SizedBox(height: 16),
          _buildCrisisInterventionCard(
            crisisIntervention['support'],
            Icons.support_agent,
          ),
          const SizedBox(height: 24),
          const Text(
            'Crisis Resources',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...(_categorizedResources['Crisis Support'] ?? []).map(
            (resource) => _buildResourceCard(resource, true),
          ),
        ],
      ),
    );
  }

  Widget _buildCrisisAlert() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700], size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Emergency Resources',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'If you\'re having thoughts of suicide or self-harm, please reach out for help immediately. You are not alone.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _makePhoneCall('911'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Call 911'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _makePhoneCall('988'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Call 988'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCrisisInterventionCard(Map<String, dynamic> intervention, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: intervention['color']),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    intervention['title'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: intervention['color'],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List<String>.from(intervention['actions']).map(
              (action) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_right,
                      color: intervention['color'],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(action)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelplinesTab() {
    final helplines = [
      ...(_categorizedResources['Crisis Support'] ?? []),
      ...(_categorizedResources['Mental Health'] ?? []),
      ...(_categorizedResources['Support Services'] ?? []),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: helplines.length,
      itemBuilder: (context, index) {
        return _buildResourceCard(helplines[index], false);
      },
    );
  }

  Widget _buildTherapistsTab() {
    final therapists = _categorizedResources['Therapists'] ?? [];

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: therapists.length,
      itemBuilder: (context, index) {
        final therapist = therapists[index];
        return _buildTherapistCard(therapist);
      },
    );
  }

  Widget _buildSupportGroupsTab() {
    final supportGroups = _categorizedResources['Support Groups'] ?? [];

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: supportGroups.length,
      itemBuilder: (context, index) {
        final group = supportGroups[index];
        return _buildSupportGroupCard(group);
      },
    );
  }

  Widget _buildResourceCard(Map<String, dynamic> resource, bool isCrisis) {
    final phone = resource['phone'];
    final website = resource['website'];
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isCrisis ? Colors.red[100] : Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            resource['icon'] ?? Icons.support_agent,
            color: isCrisis ? Colors.red : Theme.of(context).primaryColor,
          ),
        ),
        title: Text(
          resource['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(resource['description'] ?? ''),
            const SizedBox(height: 4),
            if (phone != null)
              Text(
                'Phone: ${MentalHealthResourcesService.instance.formatPhoneNumber(phone)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            if (resource['availability'] != null)
              Text('Available: ${resource['availability']}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'call':
                if (phone != null) _makePhoneCall(phone);
                break;
              case 'website':
                if (website != null) _launchWebsite(website);
                break;
            }
          },
          itemBuilder: (context) => [
            if (phone != null)
              const PopupMenuItem(
                value: 'call',
                child: Row(
                  children: [
                    Icon(Icons.phone),
                    SizedBox(width: 8),
                    Text('Call'),
                  ],
                ),
              ),
            if (website != null)
              const PopupMenuItem(
                value: 'website',
                child: Row(
                  children: [
                    Icon(Icons.web),
                    SizedBox(width: 8),
                    Text('Website'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTherapistCard(Map<String, dynamic> therapist) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  therapist['icon'] ?? Icons.psychology,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    therapist['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (therapist['rating'] != null)
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text('${therapist['rating']}'),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (therapist['specialty'] != null)
              Text(
                'Specialty: ${therapist['specialty']}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            if (therapist['category'] != null)
              Text('Type: ${therapist['category']}'),
            if (therapist['address'] != null)
              Text('Location: ${therapist['address']}'),
            if (therapist['languages'] != null)
              Text('Languages: ${(therapist['languages'] as List).join(', ')}'),
            if (therapist['sessionType'] != null)
              Text('Sessions: ${(therapist['sessionType'] as List).join(', ')}'),
            const SizedBox(height: 12),
            Row(
              children: [
                if (therapist['acceptsInsurance'] == true)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Accepts Insurance',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const Spacer(),
                if (therapist['phone'] != null)
                  ElevatedButton.icon(
                    onPressed: () => _makePhoneCall(therapist['phone']),
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Call'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportGroupCard(Map<String, dynamic> group) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  group['icon'] ?? Icons.group,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    group['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (group['description'] != null)
              Text(group['description']),
            const SizedBox(height: 8),
            if (group['location'] != null)
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(child: Text(group['location'])),
                ],
              ),
            if (group['schedule'] != null)
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(child: Text(group['schedule'])),
                ],
              ),
            if (group['cost'] != null)
              Row(
                children: [
                  const Icon(Icons.attach_money, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(child: Text(group['cost'])),
                ],
              ),
            const SizedBox(height: 12),
            if (group['contact'] != null)
              ElevatedButton.icon(
                onPressed: () => _makePhoneCall(group['contact']),
                icon: const Icon(Icons.phone, size: 16),
                label: const Text('Contact'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showErrorDialog('Cannot make phone calls on this device');
      }
    } catch (e) {
      _showErrorDialog('Error making phone call: $e');
    }
  }

  Future<void> _launchWebsite(String website) async {
    final Uri websiteUri = Uri.parse(website);
    
    try {
      if (await canLaunchUrl(websiteUri)) {
        await launchUrl(websiteUri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorDialog('Cannot open website');
      }
    } catch (e) {
      _showErrorDialog('Error opening website: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}