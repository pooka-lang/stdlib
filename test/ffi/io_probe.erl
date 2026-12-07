%% SPDX-License-Identifier: Apache-2.0
-module(io_probe).
-export([capture/2, sized/3]).

%% Isolated stdout for this test process. The device can accept writes or
%% return an error without touching the node's real standard streams.
capture(Fail, Work) ->
    Original = group_leader(),
    Device = spawn(fun() -> device(Fail, []) end),
    group_leader(Device, self()),
    try
        Value = Work(),
        Ref = make_ref(),
        Device ! {output, self(), Ref},
        receive {Ref, Text} -> {Value, Text}
        after 1000 -> erlang:error(io_probe_timeout)
        end
    after
        group_leader(Original, self()),
        Device ! stop
    end.

device(Fail, Chunks) ->
    receive
        {io_request, From, Reply, {put_chars, _Encoding, Chars}} ->
            From ! {io_reply, Reply, case Fail of true -> {error, enospc}; false -> ok end},
            device(Fail, [Chars | Chunks]);
        {output, From, Ref} ->
            From ! {Ref, unicode:characters_to_binary(lists:reverse(Chunks))},
            device(Fail, Chunks);
        stop -> ok
    end.

%% Run Work with a device that answers size requests as a terminal would,
%% with the bare size the I/O protocol specifies:
%% Columns and Rows arrive as Pooka options; none answers enotsup.
sized(Columns, Rows, Work) ->
    Original = group_leader(),
    Device = spawn(fun() -> geometry(Columns, Rows) end),
    group_leader(Device, self()),
    try
        Work()
    after
        group_leader(Original, self()),
        Device ! stop
    end.

geometry(Columns, Rows) ->
    receive
        {io_request, From, Reply, {get_geometry, Which}} ->
            Size = case Which of columns -> Columns; rows -> Rows end,
            Answer = case Size of
                none -> {error, enotsup};
                {some, N} -> N
            end,
            From ! {io_reply, Reply, Answer},
            geometry(Columns, Rows);
        {io_request, From, Reply, _} ->
            From ! {io_reply, Reply, {error, request}},
            geometry(Columns, Rows);
        stop -> ok
    end.
