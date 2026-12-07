import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/user_avatar_badge.dart';

class DashboardHeader extends StatelessWidget {
  final String brandName;
  final String username;
  final VoidCallback onProfileTap;

  const DashboardHeader({
    super.key,
    required this.brandName,
    required this.username,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            brandName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF059669),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: onProfileTap,
          customBorder: const CircleBorder(),
          child: Semantics(
            button: true,
            label: 'Profile',
            child: Tooltip(
              message: 'Profile',
              child: UserAvatarBadge(username: username, size: 36),
            ),
          ),
        ),
      ],
    );
  }
}
