import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/extensions/context_extensions.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_state.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_avatar.dart';
import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Profile page displaying user information
class ProfilePage extends StatelessWidget {
  /// Creates a ProfilePage
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..loadAll(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.pushNamed(RouteNames.settings),
          ),
        ],
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.hasError) {
            context.showErrorSnackBar(state.errorMessage!);
          }
        },
        builder: (context, state) {
          if (state.status == ProfileStatus.loading && state.user == null) {
            return const Center(child: LoadingIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => context.read<ProfileCubit>().loadAll(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildProfileHeader(context, state),
                  const SizedBox(height: 32),
                  _buildStatsSection(context, state),
                  const SizedBox(height: 24),
                  _buildMenuSection(context),
                  const SizedBox(height: 24),
                  _buildLogoutButton(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, ProfileState state) {
    final user = state.user;
    if (user == null) return const SizedBox.shrink();

    return Column(
      children: [
        AppAvatar(
          imageUrl: user.avatarUrl,
          name: user.name,
          size: 100,
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (!user.isEmailVerified) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: context.theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Email not verified',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, ProfileState state) {
    final stats = state.stats;
    if (stats == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              context,
              'Recipes',
              stats.recipesCooked.toString(),
              Icons.restaurant_menu,
            ),
            _buildStatItem(
              context,
              'Favorites',
              stats.favoriteRecipes.toString(),
              Icons.favorite,
            ),
            _buildStatItem(
              context,
              'Posts',
              stats.postsCreated.toString(),
              Icons.photo_library,
            ),
            _buildStatItem(
              context,
              'Devices',
              stats.devicesPaired.toString(),
              Icons.devices,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: context.theme.colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _buildMenuItem(
            context,
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () => context.pushNamed(RouteNames.editProfile),
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () {},
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            onTap: () {},
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.info_outline,
            title: 'About',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout),
        label: const Text('Sign Out'),
        style: OutlinedButton.styleFrom(
          foregroundColor: context.theme.colorScheme.error,
          side: BorderSide(color: context.theme.colorScheme.error),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            child: Text(
              'Sign Out',
              style: TextStyle(color: context.theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}
