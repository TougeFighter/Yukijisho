import 'package:flutter/material.dart';
import 'package:spaces/spaces.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/pages.dart';
import 'package:yuuna/utils.dart';

/// The content of the dialog used for changing the target language or app
/// locale.
class LanguageDialogPage extends BasePage {
  /// Create an instance of this page.
  const LanguageDialogPage({
    required this.isFirstTimeSetup,
    super.key,
  });

  /// Whether or not it is the first time setup.
  final bool isFirstTimeSetup;

  @override
  BasePageState createState() => _LanguageDialogPageState();
}

class _LanguageDialogPageState extends BasePageState<LanguageDialogPage> {
  int _languageDropdownGeneration = 0;

  Future<void> _onTargetLanguageChanged(Language language) async {
    if (language.locale.toLanguageTag() ==
        appModel.targetLanguage.locale.toLanguageTag()) {
      return;
    }

    bool confirmed = widget.isFirstTimeSetup;
    if (!confirmed) {
      confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(t.language_profile_switch_title),
              content: Text(
                '${t.language_profile_switch_description}\n\n'
                '${language.languageName}',
              ),
              actions: [
                TextButton(
                  child: Text(t.dialog_cancel),
                  onPressed: () => Navigator.pop(dialogContext, false),
                ),
                TextButton(
                  child: Text(t.language_profile_switch_confirm),
                  onPressed: () => Navigator.pop(dialogContext, true),
                ),
              ],
            ),
          ) ??
          false;
    }

    if (!confirmed) {
      _languageDropdownGeneration++;
      setState(() {});
      return;
    }

    appModel.clearDictionaryResultsCache();
    await appModel.setTargetLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: widget.isFirstTimeSetup ? Text(t.first_time_setup) : null,
      titlePadding: Spacing.of(context)
          .insets
          .all
          .big
          .copyWith(bottom: Spacing.of(context).spaces.semiBig),
      contentPadding: widget.isFirstTimeSetup
          ? Spacing.of(context).insets.horizontal.big
          : MediaQuery.of(context).orientation == Orientation.portrait
              ? Spacing.of(context).insets.exceptBottom.big
              : Spacing.of(context).insets.exceptBottom.normal,
      content: buildContent(),
      actions: actions,
    );
  }

  List<Widget> get actions => [
        buildCloseButton(),
      ];

  Widget buildCloseButton() {
    return TextButton(
      child: Text(t.dialog_close),
      onPressed: () => Navigator.pop(context),
    );
  }

  Widget buildChineseSettings() {
    TextStyle? captionStyle = TextStyle(
      fontSize: 10,
      color: theme.unselectedWidgetColor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Space.semiBig(),
        Padding(
          padding: Spacing.of(context).insets.onlyLeft.small,
          child: Text(
            t.chinese_settings,
            style: TextStyle(
              fontSize: textTheme.bodySmall?.fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Space.small(),
        Padding(
          padding: Spacing.of(context).insets.onlyLeft.small,
          child: Text(t.chinese_script, style: captionStyle),
        ),
        JidoujishoDropdown<String>(
          options: const ['auto', 'simplified', 'traditional'],
          initialOption: appModel.chineseScript,
          generateLabel: (value) {
            switch (value) {
              case 'simplified':
                return t.chinese_script_simplified;
              case 'traditional':
                return t.chinese_script_traditional;
              default:
                return t.chinese_script_auto;
            }
          },
          onChanged: (value) {
            appModel.setChineseScript(value!);
            setState(() {});
          },
        ),
        const Space.small(),
        Padding(
          padding: Spacing.of(context).insets.onlyLeft.small,
          child: Text(t.chinese_font, style: captionStyle),
        ),
        JidoujishoDropdown<String>(
          options: const ['auto', 'NotoSansSC', 'NotoSansTC', 'system'],
          initialOption: appModel.chineseFontFamilySetting,
          generateLabel: (value) {
            switch (value) {
              case 'NotoSansSC':
                return 'Noto Sans SC';
              case 'NotoSansTC':
                return 'Noto Sans TC';
              case 'system':
                return t.chinese_font_system;
              default:
                return t.chinese_font_auto;
            }
          },
          onChanged: (value) {
            appModel.setChineseFontFamily(value!);
            setState(() {});
          },
        ),
        const Space.small(),
        Padding(
          padding: Spacing.of(context).insets.onlyLeft.small,
          child: Text(t.chinese_text_size, style: captionStyle),
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: appModel.chineseTextSize,
                min: 12,
                max: 32,
                divisions: 20,
                label: appModel.chineseTextSize.round().toString(),
                onChanged: (value) {
                  appModel.setChineseTextSize(value);
                  setState(() {});
                },
              ),
            ),
            SizedBox(
              width: 32,
              child: Text(
                appModel.chineseTextSize.round().toString(),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const Space.small(),
      ],
    );
  }

  Widget buildContent() {
    ScrollController contentController = ScrollController();

    return SizedBox(
      width: double.maxFinite,
      child: RawScrollbar(
        thumbVisibility: true,
        thickness: 3,
        controller: contentController,
        child: SingleChildScrollView(
          controller: contentController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isFirstTimeSetup)
                Text(
                  t.first_time_setup_description,
                  style: TextStyle(
                    fontSize: textTheme.bodySmall?.fontSize,
                  ),
                  textAlign: TextAlign.justify,
                ),
              if (widget.isFirstTimeSetup) const Space.semiBig(),
              Container(
                width: double.infinity,
                padding: Spacing.of(context).insets.all.normal,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.account_circle_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.language_profile,
                            style: TextStyle(
                              fontSize: textTheme.bodySmall?.fontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          appModel.targetLanguage.languageName,
                          style: TextStyle(
                            fontSize: textTheme.bodySmall?.fontSize,
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Space.small(),
                    Text(
                      t.language_profile_description,
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.unselectedWidgetColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Space.semiBig(),
              Padding(
                padding: Spacing.of(context).insets.onlyLeft.small,
                child: Text(
                  t.target_language,
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.unselectedWidgetColor,
                  ),
                ),
              ),
              JidoujishoDropdown<Language>(
                key: ValueKey(
                  'target_language_${appModel.targetLanguage.locale.toLanguageTag()}_$_languageDropdownGeneration',
                ),
                options: appModel.languages.values.toList(),
                initialOption: appModel.targetLanguage,
                generateLabel: (language) => language.languageName,
                onChanged: (language) {
                  _onTargetLanguageChanged(language!);
                },
              ),
              const Space.small(),
              Padding(
                padding: Spacing.of(context).insets.onlyLeft.small,
                child: Text(
                  t.app_locale,
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.unselectedWidgetColor,
                  ),
                ),
              ),
              JidoujishoDropdown<String>(
                options: JidoujishoLocalisations.localeNames.keys.toList(),
                initialOption: appModel.appLocale.toLanguageTag(),
                generateLabel: (languageTag) =>
                    JidoujishoLocalisations.localeNames[languageTag]!,
                onChanged: (languageTag) {
                  appModel.setAppLocale(languageTag!);
                  setState(() {});
                },
              ),
              const Space.small(),
              if (appModel.targetLanguage is ChineseLanguage)
                buildChineseSettings(),
              ListTile(
                dense: true,
                title: Text.rich(
                  TextSpan(
                    text: '',
                    children: <InlineSpan>[
                      WidgetSpan(
                        child: Icon(
                          Icons.info,
                          size: textTheme.bodySmall?.fontSize,
                        ),
                      ),
                      const WidgetSpan(
                        child: SizedBox(width: 8),
                      ),
                      TextSpan(
                        text: t.app_locale_warning,
                        style: TextStyle(
                          fontSize: textTheme.bodySmall?.fontSize,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
