class_name Succession
extends RefCounted

## Ulm after SPATZ. Nobody tells the collection service who is dead any more, so it asks an answering
## machine, and the answer grows more generous every other day until somebody changes the tape.

const QUEST: String = "nachfolge"
## How far the word has been stretched, from 1 for people who lie down to 5 for people who disagree.
const RULE: String = "tot_regel"
const LAST_DAY: String = "tot_letzter_tag"
const SOLVED: String = "band_geloest"
const WIDEST: int = 5
const DAYS_EACH: int = 2


## Lets the days go by that have passed since the last call. Returns the news as {"text", "bad"}.
static func pass_days(state: GameState) -> Array[Dictionary]:
	var news: Array[Dictionary] = []
	if state.quest_state(QUEST) != "active" or state.flags.has(SOLVED):
		return news
	if not state.counters.has(RULE):
		state.counters[RULE] = 1
		state.counters[LAST_DAY] = state.day()
	while int(state.counters[RULE]) < WIDEST and state.day() >= int(state.counters[LAST_DAY]) + DAYS_EACH:
		state.counters[RULE] = int(state.counters[RULE]) + 1
		state.counters[LAST_DAY] = int(state.counters[LAST_DAY]) + DAYS_EACH
		if state.residents > GameState.MIN_RESIDENTS:
			state.residents -= 1
		news = [{"text": _call(int(state.counters[RULE])), "bad": true}]
	return news


static func _call(rule: int) -> String:
	match rule:
		2:
			return Language.t("Der Ausrufer am Weinhof ruft: „Tot ist ab heute, wer sitzt!“ Überall in Ulm knacken Knie.")
		3:
			return Language.t("Der Ausrufer am Weinhof ruft: „Tot ist ab heute, wer gähnt!“ Man soll nicht daran denken. Du denkst daran.")
		4:
			return Language.t("Der Ausrufer am Weinhof ruft: „Tot ist ab heute, wer über vierzig ist!“ In Ulm sind jetzt alle neununddreißig.")
	return Language.t("Der Ausrufer am Weinhof ruft: „Tot ist ab heute, wer widerspricht!“ Es widerspricht niemand. Einer hustet und wird vorsichtshalber mitgenommen.")
