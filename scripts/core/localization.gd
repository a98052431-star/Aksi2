extends RefCounted
class_name AkaiLocalization

const TEXT := {
 "en": {"new":"NEW JOURNEY", "continue":"CONTINUE", "characters":"WARRIOR", "map":"WORLD SCROLL", "settings":"SETTINGS", "credits":"CREDITS", "back":"BACK", "resume":"RESUME", "pause":"PAUSED", "objective":"Find the forgotten shrine", "interact":"INTERACT", "jump":"JUMP", "dodge":"DODGE", "strike":"STRIKE", "mount":"RIDE / DISMOUNT", "horse":"HORSE", "mission":"THE RED LEAF", "complete":"JOURNEY COMPLETE", "language":"LANGUAGE", "audio":"MASTER VOLUME", "graphics":"GRAPHICS", "low":"LOW", "medium":"MEDIUM", "high":"HIGH", "map_desc":"A hand-painted scroll of the northern provinces.", "intro":"When the last red leaf falls, the old path remembers.", "start":"Begin the journey", "save":"Progress saved", "credits_desc":"An independent original game project.\nArt direction: Sumi-e / Japanese dark fantasy."},
 "fa": {"new":"سفر تازه", "continue":"ادامه", "characters":"جنگجو", "map":"نقشه جهان", "settings":"تنظیمات", "credits":"دست‌اندرکاران", "back":"بازگشت", "resume":"ادامه بازی", "pause":"بازی متوقف شد", "objective":"زیارتگاه فراموش‌شده را پیدا کن", "interact":"تعامل", "jump":"پرش", "dodge":"جاخالی", "strike":"ضربه", "mount":"سوار / پیاده", "horse":"اسب", "mission":"برگ سرخ", "complete":"سفر به پایان رسید", "language":"زبان", "audio":"صدای اصلی", "graphics":"گرافیک", "low":"پایین", "medium":"متوسط", "high":"بالا", "map_desc":"طوماری نقاشی‌شده از سرزمین‌های شمالی.", "intro":"وقتی آخرین برگ سرخ فرو می‌افتد، راه کهن به یاد می‌آورد.", "start":"آغاز سفر", "save":"پیشرفت ذخیره شد", "credits_desc":"یک پروژه مستقل و اوریجینال.\nهنر: نقاشی سوماِی و فانتزی تاریک ژاپنی."},
 "ja": {"new":"新しい旅", "continue":"つづける", "characters":"剣士", "map":"世界絵巻", "settings":"設定", "credits":"クレジット", "back":"戻る", "resume":"再開", "pause":"一時停止", "objective":"忘れられた祠を探す", "interact":"調べる", "jump":"跳ぶ", "dodge":"回避", "strike":"攻撃", "mount":"乗る・降りる", "horse":"馬", "mission":"赤い葉", "complete":"旅の終わり", "language":"言語", "audio":"音量", "graphics":"画質", "low":"低", "medium":"中", "high":"高", "map_desc":"北の国々を描いた手描きの絵巻。", "intro":"最後の赤い葉が落ちるとき、古い道が記憶を呼び覚ます。", "start":"旅を始める", "save":"保存しました", "credits_desc":"オリジナルのインディーゲーム。\nアート：水墨画・和風ダークファンタジー。"}
}
var language := "en"
func translate(key: String) -> String:
 return str(TEXT.get(language, TEXT.en).get(key, key))
func set_language(code: String) -> void:
 if TEXT.has(code): language = code
