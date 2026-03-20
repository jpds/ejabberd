%%%-------------------------------------------------------------------
%%% @doc XML stream parser dispatch module.
%%%
%%% Delegates to either `fxml_stream' (Expat/C) or `fxml_stream_rust'
%%% (quick-xml/Rust) depending on the configured backend.
%%%
%%% Set the backend at startup:
%%%   ejabberd_xml_stream:set_backend(expat | rust).
%%%
%%% The default is `expat' (the existing fast_xml C NIF).
%%% @end
%%%-------------------------------------------------------------------
-module(ejabberd_xml_stream).

-export([set_backend/1, get_backend/0]).
-export([new/2, new/3, parse/2, parse_element/1,
         reset/1, close/1, change_callback_pid/2]).

-define(PERSISTENT_KEY, {?MODULE, backend}).

%%====================================================================
%% Backend selection
%%====================================================================

-spec set_backend(expat | rust) -> ok.
set_backend(expat) ->
    persistent_term:put(?PERSISTENT_KEY, fxml_stream),
    ok;
set_backend(rust) ->
    persistent_term:put(?PERSISTENT_KEY, fxml_stream_rust),
    ok.

-spec get_backend() -> expat | rust.
get_backend() ->
    case backend_mod() of
        fxml_stream      -> expat;
        fxml_stream_rust -> rust
    end.

-spec backend_mod() -> module().
backend_mod() ->
    persistent_term:get(?PERSISTENT_KEY, fxml_stream).

%%====================================================================
%% Dispatch functions
%%====================================================================

new(Pid, MaxSize) ->
    (backend_mod()):new(Pid, MaxSize).

new(Pid, MaxSize, Opts) ->
    (backend_mod()):new(Pid, MaxSize, Opts).

parse(State, Data) ->
    (backend_mod()):parse(State, Data).

parse_element(Data) ->
    (backend_mod()):parse_element(Data).

reset(State) ->
    (backend_mod()):reset(State).

close(State) ->
    (backend_mod()):close(State).

change_callback_pid(State, NewPid) ->
    (backend_mod()):change_callback_pid(State, NewPid).
