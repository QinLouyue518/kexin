import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({super.key});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  
  @override
  void initState() {
    super.initState();
  }

  Future<void> _exportData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? diaryJson = prefs.getString('diary_data');
    
    if (diaryJson == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("暂无日记数据可导出")));
      return;
    }

    try {
      final List<dynamic> list = jsonDecode(diaryJson);
      // 按日期降序排序
      list.sort((a, b) => b['date'].compareTo(a['date']));

      StringBuffer sb = StringBuffer();
      sb.writeln("【我的日记导出】\n");
      
      for (var item in list) {
        sb.writeln("📅 ${item['date']}");
        if (item['mood_keyword'] != null) sb.writeln("Mood: ${item['mood_keyword']}");
        sb.writeln("-------------------");
        sb.writeln(item['content']);
        sb.writeln("\n\n");
      }

      final String exportString = sb.toString();
      
      // 复制到剪贴板
      await Clipboard.setData(ClipboardData(text: exportString));
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("已复制纯文本"),
            content: Text("已将 ${list.length} 篇日记整理为纯文本格式并复制到剪贴板。\n\n您可以直接粘贴到 Word、备忘录或微信中。"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("好的")),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("导出失败: $e")));
    }
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    // 清除 AI 报告缓存等非核心数据
    final keys = prefs.getKeys();
    int count = 0;
    for (String key in keys) {
      if (key.startsWith('report_cache_')) {
        await prefs.remove(key);
        count++;
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("已清理 $count 条缓存数据")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("隐私与数据", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("数据管理", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.file_copy_outlined, color: Colors.blue, size: 20),
                  ),
                  title: const Text("导出日记文本", style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text("生成纯文本格式并复制到剪贴板", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  onTap: _exportData,
                ),
                const Divider(height: 1, indent: 60),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.cleaning_services_outlined, color: Colors.orange, size: 20),
                  ),
                  title: const Text("清除缓存", style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text("清理 AI 报告缓存等临时文件", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  onTap: _clearCache,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              "注意：目前数据仅保存在您的本地设备上。建议定期将日记文本粘贴到云笔记中备份。",
              style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
