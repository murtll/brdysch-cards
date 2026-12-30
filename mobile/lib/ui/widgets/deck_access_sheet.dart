import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/local/app_database.dart';
import '../../data/remote/api_client.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../../utils/invite_link.dart';
import '../../utils/native_share.dart';
import '../screens/auth_screen.dart';

class DeckAvatar extends StatelessWidget {
  const DeckAvatar({
    super.key,
    required this.name,
    required this.colorIndex,
    this.size = 36,
    this.ringColor,
  });

  final String name;
  final int colorIndex;
  final double size;
  final Color? ringColor;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final s = parts.first;
      return s.length >= 2 ? s.substring(0, 2).toUpperCase() : s.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final palette = <(Color bg, Color fg)>[
      (c.accentSoft, c.accentInk),
      (c.successSoft, c.success),
      (c.warnSoft, c.warn),
      (c.surfaceMuted, c.inkSoft),
    ];
    final pair = palette[colorIndex % palette.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: pair.$1,
        shape: BoxShape.circle,
        border: ringColor != null ? Border.all(color: ringColor!, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: (size * 0.36).roundToDouble(),
          fontWeight: FontWeight.w600,
          color: pair.$2,
          height: 1,
        ),
      ),
    );
  }
}

Future<bool?> showDeckAccessSheet({
  required BuildContext context,
  required AppController controller,
  required DeckView deck,
}) {
  return showCupertinoModalPopup<bool>(
    context: context,
    builder: (ctx) => _DeckAccessSheet(controller: controller, deck: deck),
  );
}

class _DeckAccessSheet extends StatefulWidget {
  const _DeckAccessSheet({
    required this.controller,
    required this.deck,
  });

  final AppController controller;
  final DeckView deck;

  @override
  State<_DeckAccessSheet> createState() => _DeckAccessSheetState();
}

class _DeckAccessSheetState extends State<_DeckAccessSheet> {
  DeckAccessInfo? _info;
  bool _loading = true;
  bool _inviteBusy = false;
  String _selectedInviteRole = 'viewer';
  String? _error;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _info = widget.controller.cachedDeckAccess(widget.deck.id);
    if (widget.controller.isSignedIn) {
      _load();
    } else {
      _loading = false;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final info = await widget.controller.refreshDeckAccess(widget.deck.id);
      if (!mounted) return;
      setState(() {
        _info = info;
        _loading = false;
      });
      if (info != null && info.myRole == 'owner' && !widget.deck.isBoard) {
        await _ensureInviteForRole(_selectedInviteRole);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _ensureInviteForRole(String role, {bool reset = false}) async {
    final current = role == 'editor' ? _info?.editorInvite : _info?.viewerInvite;
    if (!reset && current != null) return;
    setState(() {
      _inviteBusy = true;
      _error = null;
    });
    try {
      await widget.controller.getOrCreateDeckInvite(widget.deck.id, role, reset: reset);
      if (!mounted) return;
      setState(() {
        _info = widget.controller.cachedDeckAccess(widget.deck.id);
        _inviteBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _inviteBusy = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _copyInviteUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _shareInviteUrl(String url, String role) async {
    final roleLabel = role == 'editor' ? 'edit' : 'study';
    final ok = await shareInviteText(
      title: 'Join “${widget.deck.title}” on Brdysch Cards',
      text: 'Join my “${widget.deck.title}” flashcard deck on Brdysch Cards ($roleLabel access): $url',
    );
    if (!ok) {
      await _copyInviteUrl(url);
    }
  }

  Future<void> _openMemberActions(DeckMemberInfo member) async {
    final c = context.bc;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(member.name),
        message: Text(member.email.isNotEmpty ? member.email : 'Shared member'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.of(ctx).pop();
              if (member.role != 'editor') {
                await _changeRole(member.userId, 'editor');
              }
            },
            child: Text(
              member.role == 'editor' ? '✓  Editor (can edit cards)' : 'Editor (can edit cards)',
              style: TextStyle(fontWeight: member.role == 'editor' ? FontWeight.w600 : FontWeight.w400),
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.of(ctx).pop();
              if (member.role != 'viewer') {
                await _changeRole(member.userId, 'viewer');
              }
            },
            child: Text(
              member.role == 'viewer' ? '✓  Viewer (read-only)' : 'Viewer (read-only)',
              style: TextStyle(fontWeight: member.role == 'viewer' ? FontWeight.w600 : FontWeight.w400),
            ),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _removeMember(member);
            },
            child: Text('Remove access', style: TextStyle(color: c.danger)),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _changeRole(String userId, String role) async {
    try {
      final updated = await widget.controller.updateMemberRole(widget.deck.id, userId, role);
      if (mounted) setState(() => _info = updated);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _removeMember(DeckMemberInfo member) async {
    try {
      await widget.controller.removeMember(widget.deck.id, member.userId);
      if (mounted) setState(() => _info = widget.controller.cachedDeckAccess(widget.deck.id));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _leaveDeck() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dCtx) => CupertinoAlertDialog(
        title: const Text('Leave shared deck?'),
        content: Text('“${widget.deck.title}” will be removed from your account. You can rejoin only with a new invite.'),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.of(dCtx).pop(false), child: const Text('Cancel')),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.controller.deleteDeck(widget.deck.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final ctrl = widget.controller;
    final deck = widget.deck;
    final myRole = _info?.myRole ?? deck.accessRole;
    final isOwnerPersonal = myRole == 'owner' && !deck.isBoard;
    final members = _info?.members ??
        [
          for (final p in deck.membersPreview)
            DeckMemberInfo(
              userId: p.userId,
              name: p.name,
              email: '',
              role: p.role,
              source: p.role == 'owner' ? 'owner' : (deck.isBoard ? 'board' : 'invite'),
              isSelf: p.userId == ctrl.activeOwnerId,
              joinedAt: 0,
            ),
        ];

    final activeInvite = _selectedInviteRole == 'editor' ? _info?.editorInvite : _info?.viewerInvite;
    final inviteUrl = activeInvite == null ? null : buildInviteUrl(ctrl.appBaseUrl, activeInvite.token);

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: c.lineStrong, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Close', style: TextStyle(fontSize: 15, color: c.inkMuted)),
                    ),
                    Expanded(
                      child: Text(
                        'Deck access',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink),
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Done', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.accent)),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.line),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: !ctrl.isSignedIn
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: c.surfaceSunken,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.line),
                              ),
                              child: Column(
                                children: [
                                  Icon(LucideIcons.lock, size: 28, color: c.inkMuted),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Brdysch account required',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.ink),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Sign in with Brdysch ID to share this deck via invite link and collaborate with other users.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 13, color: c.inkMuted),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).push(
                                        CupertinoPageRoute(builder: (_) => AuthScreen(controller: ctrl)),
                                      );
                                    },
                                    child: const Text('Sign in with Brdysch ID'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_error != null) ...[
                              Container(
                                padding: const EdgeInsets.all(10),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: c.dangerSoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(_error!, style: TextStyle(fontSize: 12, color: c.danger)),
                              ),
                            ],
                            if (isOwnerPersonal) ...[
                              Row(
                                children: [
                                  Text(
                                    'Invite link',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: c.surfaceMuted,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Account required',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: c.inkMuted),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: c.surfaceSunken,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: c.line),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Permission for invited users',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.inkMuted),
                                    ),
                                    const SizedBox(height: 6),
                                    CupertinoSlidingSegmentedControl<String>(
                                      groupValue: _selectedInviteRole,
                                      backgroundColor: c.surfaceMuted,
                                      thumbColor: c.surface,
                                      onValueChanged: (role) {
                                        if (role == null) return;
                                        setState(() {
                                          _selectedInviteRole = role;
                                          _copied = false;
                                        });
                                        _ensureInviteForRole(role);
                                      },
                                      children: {
                                        'viewer': Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 6),
                                          child: Text(
                                            'Viewer (read-only)',
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink),
                                          ),
                                        ),
                                        'editor': Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 6),
                                          child: Text(
                                            'Editor (can edit)',
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink),
                                          ),
                                        ),
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 38,
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            decoration: BoxDecoration(
                                              color: c.surface,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: c.line),
                                            ),
                                            alignment: Alignment.centerLeft,
                                            child: _inviteBusy && inviteUrl == null
                                                ? const CupertinoActivityIndicator(radius: 8)
                                                : Text(
                                                    inviteUrl ?? 'Generating link...',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 12, color: c.inkSoft),
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        FilledButton(
                                          onPressed: inviteUrl == null ? null : () => _copyInviteUrl(inviteUrl),
                                          child: Text(_copied ? 'Copied' : 'Copy'),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox(
                                          height: 38,
                                          width: 38,
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                                            onPressed: inviteUrl == null
                                                ? null
                                                : () => _shareInviteUrl(inviteUrl, _selectedInviteRole),
                                            child: Icon(LucideIcons.share2, size: 16, color: c.inkSoft),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _selectedInviteRole == 'editor'
                                                ? 'Anyone with a Brdysch account can join as Editor.'
                                                : 'Anyone with a Brdysch account can join as Viewer.',
                                            style: TextStyle(fontSize: 11, color: c.inkMuted),
                                          ),
                                        ),
                                        CupertinoButton(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          onPressed: _inviteBusy
                                              ? null
                                              : () => _ensureInviteForRole(_selectedInviteRole, reset: true),
                                          child: Text(
                                            'Reset link',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.danger),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                            Row(
                              children: [
                                Text(
                                  'Who has access',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: c.surfaceMuted,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${members.length}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.inkSoft),
                                  ),
                                ),
                                const Spacer(),
                                if (_loading) const CupertinoActivityIndicator(radius: 8),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.line),
                              ),
                              child: members.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        _loading ? 'Loading members...' : 'Only you have access.',
                                        style: TextStyle(fontSize: 13, color: c.inkMuted),
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        for (var i = 0; i < members.length; i++) ...[
                                          if (i > 0) Divider(height: 1, indent: 12, endIndent: 12, color: c.line),
                                          _MemberRow(
                                            member: members[i],
                                            colorIndex: i,
                                            canManage: isOwnerPersonal && members[i].role != 'owner',
                                            onTapRole: () => _openMemberActions(members[i]),
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                            if (isOwnerPersonal) ...[
                              const SizedBox(height: 10),
                              Text(
                                'Tap a member\'s role badge to switch between Editor and Viewer or remove access.',
                                style: TextStyle(fontSize: 11, color: c.inkFaint),
                              ),
                            ],
                            if (!isOwnerPersonal && !deck.isBoard) ...[
                              const SizedBox(height: 18),
                              OutlinedButton.icon(
                                onPressed: _leaveDeck,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: c.danger,
                                  side: BorderSide(color: c.danger.withValues(alpha: 0.35)),
                                ),
                                icon: const Icon(LucideIcons.logOut, size: 15),
                                label: const Text('Leave shared deck'),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.colorIndex,
    required this.canManage,
    required this.onTapRole,
  });

  final DeckMemberInfo member;
  final int colorIndex;
  final bool canManage;
  final VoidCallback onTapRole;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final roleLabel = switch (member.role) {
      'owner' => 'Owner',
      'editor' => 'Editor',
      _ => 'Viewer',
    };
    final isEditor = member.role == 'editor';
    final subParts = <String>[
      if (member.email.isNotEmpty) member.email,
      if (member.source == 'invite') 'via link',
      if (member.source == 'board') 'via board',
    ];

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isEditor ? c.accentSoft : c.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
        border: member.role == 'viewer' ? Border.all(color: c.line) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            roleLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isEditor
                  ? c.accentInk
                  : (member.role == 'owner' ? c.inkSoft : c.inkMuted),
            ),
          ),
          if (canManage) ...[
            const SizedBox(width: 3),
            Icon(
              LucideIcons.chevronDown,
              size: 12,
              color: isEditor ? c.accentInk : c.inkMuted,
            ),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          DeckAvatar(name: member.name, colorIndex: colorIndex, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
                      ),
                    ),
                    if (member.isSelf) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: c.surfaceMuted,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'You',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.inkMuted),
                        ),
                      ),
                    ],
                  ],
                ),
                if (subParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (canManage)
            CupertinoButton(padding: EdgeInsets.zero, minimumSize: Size.zero, onPressed: onTapRole, child: pill)
          else
            pill,
        ],
      ),
    );
  }
}
