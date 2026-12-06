%% SPDX-License-Identifier: Apache-2.0
-module(file_probe).
-export([elsewhere/1]).

%% Run Work in a fresh process and return its result, so a test can use a
%% file from a process that did not open it.
elsewhere(Work) ->
    Parent = self(),
    {Pid, Ref} = spawn_monitor(fun() -> Parent ! {self(), Work()} end),
    receive
        {Pid, Result} -> erlang:demonitor(Ref, [flush]), Result
    end.
