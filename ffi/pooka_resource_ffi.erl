%% SPDX-License-Identifier: Apache-2.0

-module(pooka_resource_ffi).

-export([read/2]).

%% Find the application on the code path without interning the supplied name.
%% Both code:where_is_file and the primitive loader can see escript entries.
read(Package, Path) ->
    case {package_name(Package), resource_parts(Path)} of
        {false, _} -> {error, <<"Invalid package name">>};
        {_, error} -> {error, <<"Expected a relative resource path">>};
        {true, {ok, Parts}} ->
            case code:where_is_file(binary_to_list(Package) ++ ".app") of
                non_existing -> {error, <<"Package is not on the code path">>};
                Application ->
                    Root = filename:dirname(filename:dirname(Application)),
                    read_file(filename:join([Root, "priv" | Parts]))
            end
    end.

read_file(Filename) ->
    case erl_prim_loader:get_file(Filename) of
        {ok, Bytes, _} -> {ok, Bytes};
        error -> {error, <<"Could not read package resource">>}
    end.

package_name(Package) ->
    case re:run(Package, <<"^[A-Za-z0-9_][A-Za-z0-9_-]*$">>,
                [{capture, none}, dollar_endonly]) of
        match -> true;
        nomatch -> false
    end.

resource_parts(Path) ->
    Parts = binary:split(Path, <<"/">>, [global]),
    case lists:any(fun(Part) ->
        Part =:= <<>> orelse Part =:= <<".">> orelse Part =:= <<"..">>
    end, Parts) orelse binary:match(Path, [<<0>>, <<92>>, <<":">>]) =/= nomatch of
        true -> error;
        false ->
            case unicode:characters_to_list(Path) of
                Chars when is_list(Chars) -> {ok, string:split(Chars, "/", all)};
                _ -> error
            end
    end.
