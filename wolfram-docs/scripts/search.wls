#!/usr/bin/env wolframscript
(* Usage: wolframscript -file search.wls "query" [limit=10] [start=1]
   Searches the locally installed documentation index.
   Prints one match per line:  Type | URI | short summary
   URIs like ref/Plot or guide/NeuralNetworks can be passed straight to fetch.sh. *)

Needs["DocumentationSearch`"];

args = Rest[$ScriptCommandLine];
If[args === {}, Print["Usage: search.wls \"query\" [limit] [start]"]; Exit[1]];

query = First[args];
limit = If[Length[args] >= 2, ToExpression[args[[2]]], 10];
start = If[Length[args] >= 3, ToExpression[args[[3]]], 1];

result = Association @ SearchDocumentation[query,
	"MetaData" -> {"Type", "URI", "ShortenedSummary"},
	"Start" -> start, "Limit" -> limit
];

Print[result["TotalMatches"], " matches (showing ", start, "-", start + Length[result["Matches"]] - 1, ")"];
If[ ListQ[result["Suggestions"]] && result["Suggestions"] =!= {},
	Print["Suggestions: ", StringRiffle[ToString /@ result["Suggestions"], ", "]]
];
Scan[Print[StringRiffle[ToString /@ #, " | "]] &, result["Matches"]];
