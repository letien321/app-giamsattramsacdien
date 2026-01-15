import 'package:flutter/material.dart';

class CustomerTabBar extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onTabChange;
  final bool isCharging;

  const CustomerTabBar({
    super.key,
    required this.activeTab,
    required this.onTabChange,
    required this.isCharging,
  });

  List<_TabItem> _tabs() {
    final base = <_TabItem>[
      _TabItem(id: "home", label: "Trang chủ", icon: Icons.home_outlined),
    ];

    if (isCharging) {
      base.add(_TabItem(id: "charging", label: "Đang sạc", icon: Icons.bolt));
    }

    base.addAll([
      _TabItem(id: "history", label: "Lịch sử", icon: Icons.history),
      _TabItem(id: "account", label: "Tài khoản", icon: Icons.person_outline),
    ]);

    return base;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          )
        ],
      ),
      child: Row(
        children: tabs.map((t) {
          final isActive = activeTab == t.id;
          final color = isActive ? const Color(0xFF16A34A) : Colors.grey.shade500;
          return Expanded(
            child: InkWell(
              onTap: () => onTabChange(t.id),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(t.icon, size: 22, color: color),
                  const SizedBox(height: 4),
                  Text(
                    t.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TabItem {
  final String id;
  final String label;
  final IconData icon;
  _TabItem({required this.id, required this.label, required this.icon});
}
