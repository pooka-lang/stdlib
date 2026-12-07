%% SPDX-License-Identifier: Apache-2.0
-module(cleanup_probe).
-export([attempt/1, origin/1, deep/0, note/1, notes/0, raise_exit/1, raise_throw/1]).

%% Catch whatever Work raises, as {ok, Value} or {error, Class, Text}.
attempt(Work) ->
    try {ok, Work()}
    catch Class:Reason ->
        {error, {atom_to_binary(Class), unicode:characters_to_binary(io_lib:format("~tp", [Reason]))}}
    end.

%% A log of what ran, kept in the test process.
note(Text) -> put(cleanup_notes, [Text | notes_raw()]), nil.
notes() -> Notes = lists:reverse(notes_raw()), erase(cleanup_notes), Notes.
notes_raw() -> case get(cleanup_notes) of undefined -> []; Found -> Found end.

raise_exit(Text) -> exit(Text).
raise_throw(Text) -> throw(Text).

%% The function at the top of the stack trace Work raised with, to show the
%% trace survives being raised again.
origin(Work) ->
    try Work(), <<"returned">>
    catch _:_:Stack ->
        [{Module, Function, _, _} | _] = Stack,
        unicode:characters_to_binary(io_lib:format("~p:~p", [Module, Function]))
    end.

%% Raise from a frame that stays on the stack: the call is not in tail
%% position, so the trace starts here.
deep() ->
    _ = erlang:error(probe_deep),
    nil.
