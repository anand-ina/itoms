import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/constants/app_constants.dart';
import '../app/routes/app_routes.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

import '../features/auth/constants/auth_constants.dart';
import '../features/auth/presentation/widgets/change_password_dialog.dart';

class CustomHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;

  const CustomHeader({super.key, this.onMenuPressed});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: false,
      backgroundColor: const Color(0xFFEEF3F4),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'change_password') {
                showDialog(
                  context: context,
                  builder: (dialogContext) => const ChangePasswordDialog(),
                );
              } else if (value == 'logout') {
                await context.read<AuthCubit>().logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.login,
                    (route) => false,
                  );
                }
              }
            },
            offset: const Offset(0, 48),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  ),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 20, color: Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 0),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B), size: 20),
              ],
            ),
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'change_password',
                child: Row(
                  children: const [
                    Icon(Icons.lock_outline, size: 18, color: Color(0xFF64748B)),
                    SizedBox(width: 8),
                    Text(AuthConstants.changePasswordTitle),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: const [
                    Icon(Icons.logout, size: 18, color: Colors.redAccent),
                    SizedBox(width: 8),
                    Text(AuthConstants.logoutTitle, style: TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],

      title: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: Colors.transparent,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        child: Row(
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // if (widget.onMenuPressed != null) ...[
                //   IconButton(
                //     icon: const Icon(Icons.menu, color: Color(0xFF1E293B)),
                //     onPressed: widget.onMenuPressed,
                //   ),
                //   const SizedBox(width: 8),
                // ],
                Image.network(
                  AppConstants.logoUrl,
                  height: 32,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C40BA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.payment, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'ina Payments',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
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
    );
  }
}
