import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/controllers/auth%20controllers/login_controller.dart';
import 'package:smart_becho_customer/controllers/dashboard%20controller/customer_dashboard_controller.dart';
import 'package:smart_becho_customer/core/services/shareprefs_services.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';

class CustomerProfileScreen extends StatelessWidget {
  CustomerProfileScreen({super.key});
   final Customer customer = Get.arguments ?? Customer.empty();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
            stops: [0.0, 0.4],
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildProfileAppBar(),
            SliverToBoxAdapter(child: _buildProfileHeader()),
            SliverToBoxAdapter(child: _buildStatsRow()),
            SliverToBoxAdapter(child: _buildContactSection()),
            SliverToBoxAdapter(child: _buildAddressesSection()),
            //  SliverToBoxAdapter(child: _buildDocumentsSection()),
            //  SliverToBoxAdapter(child: _buildQuickActions()),
            SliverToBoxAdapter(child: _buildAccountSettings()),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFFF8FAFC),
      elevation: 0,
      centerTitle: true,
      leading: Container(
        margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF6B7280),
            size: 18,
          ),
          onPressed: () => Get.back(),
        ),
      ),

      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          'Profile',
          style: AppStyles.custom(
            color: const Color(0xFF111827),
            size: 18,
            weight: FontWeight.w600,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
              stops: [0.0, 0.4],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Photo
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child:
                    customer!.profilePhotoUrl != null
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: CachedNetworkImage(
                            imageUrl: customer!.profilePhotoUrl!,
                            fit: BoxFit.cover,
                            placeholder:
                                (context, url) => Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF6366F1),
                                    ),
                                  ),
                                ),
                            errorWidget:
                                (context, url, error) => _buildDefaultAvatar(),
                          ),
                        )
                        : _buildDefaultAvatar(),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Name and Details
          Text(
            customer!.name,
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 24,
              weight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'customer! ID: ${customer!.id}',
              style: AppStyles.custom(
                color: const Color(0xFF6366F1),
                size: 12,
                weight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: Colors.grey[600],
                size: 16,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  customer!.location,
                  style: AppStyles.custom(
                    color: const Color(0xFF6B7280),
                    size: 14,
                    weight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
      ),
      child: Center(
        child: Text(
          customer!.name.isNotEmpty ? customer!.name[0].toUpperCase() : 'U',
          style: AppStyles.custom(
            color: Colors.white,
            size: 36,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    final memberSince = _formatMemberSince(customer!.createdAt);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Member Since',
              memberSince,
              Icons.calendar_today_outlined,
              const Color(0xFF10B981),
              const Color(0xFFD1FAE5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Documents',
              '${customer!.documents.length}',
              Icons.description_outlined,
              const Color(0xFF3B82F6),
              const Color(0xFFDBEAFE),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Addresses',
              '${customer!.addresses.length + 1}', // +1 for primary
              Icons.home_outlined,
              const Color(0xFFEF4444),
              const Color(0xFFFEE2E2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 16,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppStyles.custom(
              color: const Color(0xFF6B7280),
              size: 10,
              weight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return _buildSectionContainer(
      'Contact Information',
      Icons.contact_phone_outlined,
      [
        _buildInfoTile(
          'Email',
          customer!.email,
          Icons.email_outlined,
          onTap: () => _launchEmail(customer!.email),
        ),
        _buildInfoTile(
          'Primary Phone',
          customer!.primaryPhone,
          Icons.phone_outlined,
          onTap: () => _makeCall(customer!.primaryPhone),
        ),
        if (customer!.alternatePhones.isNotEmpty)
          ...customer!.alternatePhones
              .map(
                (phone) => _buildInfoTile(
                  'Alternate Phone',
                  phone,
                  Icons.phone_android_outlined,
                  onTap: () => _makeCall(phone),
                ),
              )
              .toList(),
      ],
    );
  }

  Widget _buildAddressesSection() {
    final allAddresses = [customer!.primaryAddress, ...customer!.addresses];

    return _buildSectionContainer(
      'Addresses',
      Icons.location_on_outlined,
      allAddresses.asMap().entries.map((entry) {
        final index = entry.key;
        final address = entry.value;
        return _buildInfoTile(
          index == 0 ? 'Primary Address' : 'Address ${index}',
          address,
          index == 0 ? Icons.home_outlined : Icons.location_on_outlined,
          onTap: () => _openMap(address),
        );
      }).toList(),
    );
  }

  Widget _buildDocumentsSection() {
    if (customer!.documents.isEmpty) {
      return _buildSectionContainer('Documents', Icons.description_outlined, [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: Colors.grey[400],
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'No documents uploaded',
                style: AppStyles.custom(
                  color: const Color(0xFF6B7280),
                  size: 14,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ]);
    }

    return _buildSectionContainer(
      'Documents',
      Icons.description_outlined,
      customer!.documents.asMap().entries.map((entry) {
        final index = entry.key;
        final document = entry.value;
        return _buildInfoTile(
          'Document ${index + 1}',
          _getDocumentName(document),
          Icons.description_outlined,
          onTap: () => _viewDocument(document),
          trailing: const Icon(
            Icons.visibility_outlined,
            color: Color(0xFF6366F1),
            size: 20,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {
        'title': 'Call',
        'icon': Icons.phone_outlined,
        'color': const Color(0xFF10B981),
        'bg': const Color(0xFFD1FAE5),
      },
      {
        'title': 'Message',
        'icon': Icons.message_outlined,
        'color': const Color(0xFF3B82F6),
        'bg': const Color(0xFFDBEAFE),
      },
      {
        'title': 'Email',
        'icon': Icons.email_outlined,
        'color': const Color(0xFFEF4444),
        'bg': const Color(0xFFFEE2E2),
      },
      {
        'title': 'Location',
        'icon': Icons.location_on_outlined,
        'color': const Color(0xFF8B5CF6),
        'bg': const Color(0xFFEDE9FE),
      },
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 20,
              weight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children:
                actions.map((action) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: _buildQuickActionCard(
                        title: action['title'] as String,
                        icon: action['icon'] as IconData,
                        iconColor: action['color'] as Color,
                        backgroundColor: action['bg'] as Color,
                        onTap:
                            () => _handleQuickAction(action['title'] as String),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
    List<Map<String, dynamic>> settings = [
      {'title': 'Privacy Settings', 'icon': Icons.privacy_tip_outlined},
      // {'title': 'Notification Settings', 'icon': Icons.notifications_outlined},
      {'title': 'Support & Help', 'icon': Icons.help_outline},
      {
        'title': 'logout',
        'icon': Icons.logout_rounded,
        'isDestructive': true,
        'onTap': () => logout(),
      },
    ];

    return _buildSectionContainer(
      'Account Settings',
      Icons.settings_outlined,
      settings
          .map(
            (setting) => _buildSettingTile(
              setting['title'] as String,
              setting['icon'] as IconData,
              isDestructive: setting['isDestructive'] as bool? ?? false,
              onTap: setting['onTap'],
            ),
          )
          .toList(),
    );
  }
    // Log out
  void logout() async {
    Get.delete<LoginController>();
    Get.deleteAll();
    await SharedPreferencesHelper.clearAll();
    Get.toNamed(AppRoutes.login);
  }


  Widget _buildSectionContainer(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFF6366F1), size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: AppStyles.custom(
                    color: const Color(0xFF111827),
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ...children.asMap().entries.map((entry) {
            final index = entry.key;
            final child = entry.value;
            return Column(
              children: [
                if (index > 0) Divider(color: Colors.grey[200], height: 1),
                child,
              ],
            );
          }).toList(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String subtitle,
    IconData icon, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF6B7280), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppStyles.custom(
                      color: const Color(0xFF6B7280),
                      size: 12,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppStyles.custom(
                      color: const Color(0xFF111827),
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? Icon(
                      Icons.chevron_right,
                      color: Colors.grey[400],
                      size: 20,
                    )
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    String title,
    IconData icon, {
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    isDestructive
                        ? const Color(0xFFEF4444).withOpacity(0.1)
                        : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color:
                    isDestructive
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF6B7280),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppStyles.custom(
                  color:
                      isDestructive
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF111827),
                  size: 16,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppStyles.custom(
                  color: const Color(0xFF374151),
                  size: 12,
                  weight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatMemberSince(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference < 30) {
      return '${difference}d ago';
    } else if (difference < 365) {
      return '${(difference / 30).round()}m ago';
    } else {
      return '${(difference / 365).round()}y ago';
    }
  }

  String _getDocumentName(String documentUrl) {
    // Extract filename from URL or return a generic name
    final uri = Uri.tryParse(documentUrl);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.last;
    }
    return 'Document';
  }

  void _launchEmail(String email) {
    // Implement email launch
    Get.snackbar('Action', 'Opening email client for $email');
  }

  void _makeCall(String phone) {
    // Implement phone call
    Get.snackbar('Action', 'Calling $phone');
  }

  void _openMap(String address) {
    // Implement map opening
    Get.snackbar('Action', 'Opening map for $address');
  }

  void _viewDocument(String documentUrl) {
    // Implement document viewing
    Get.snackbar('Action', 'Opening document');
  }

  void _handleQuickAction(String action) {
    switch (action) {
      case 'Call':
        _makeCall(customer!.primaryPhone);
        break;
      case 'Message':
        Get.snackbar('Action', 'Opening messages');
        break;
      case 'Email':
        _launchEmail(customer!.email);
        break;
      case 'Location':
        _openMap(customer!.primaryAddress);
        break;
    }
  }
}
