:- module(proylcc, 
    [  
        randomBlock/2,
        shoot/5    
    ]).

randomAux(2, R):- 
    random_between(1, 2, Exp),
    R is 2 ** Exp, !.

randomAux(3, R):- 
    random_between(1, 2, Exp),
    R is 2 ** Exp, !.

randomAux(4, R):- 
    random_between(1, 3, Exp),
    R is 2 ** Exp, !.

randomAux(5, R):- 
    random_between(1, 4, Exp),
    R is 2 ** Exp, !.

randomAux(6, R):- 
    random_between(1, 5, Exp),
    R is 2 ** Exp, !.

randomAux(7, R):- 
    random_between(1, 6, Exp),
    R is 2 ** Exp, !.

randomAux(8, R):- 
    random_between(1, 6, Exp),
    R is 2 ** Exp, !.

randomAux(9, R):- 
    random_between(1, 6, Exp),
    R is 2 ** Exp, !.

randomAux(13, R):- 
    random_between(4, 9, Exp),
    R is 2 ** Exp, !.

randomAux(PotenciaMaxima, R):-
    PM is floor(PotenciaMaxima) - 3,
    Min is max(1, PM - 5),  
    random_between(Min, PM, Exp),
    R is 2 ** Exp.

log_base_2(X, Resultado) :-
    Resultado is log(X) / log(2).

buscar_mayor_lista([], 2).
buscar_mayor_lista([X|Xs], Max) :-
    ( number(X) -> 
        buscar_mayor_lista(Xs, MaxResto),
        Max is max(X, MaxResto)
    ; buscar_mayor_lista(Xs, Max)
    ).



randomBlock(G, NumeroRandomEnRango) :-
    buscar_mayor_lista(G, NumeroMayor),
    log_base_2(NumeroMayor, ExponenteFloat),
    ExponenteMayor is floor(ExponenteFloat),
    randomAux(ExponenteMayor, NumeroRandomEnRango),! .
randomBlock(_, 2).

bloque_valido(Bloque, Grilla) :-
    buscar_mayor_lista(Grilla, Max),
    log_base_2(Max, ExpMaxF),
    Exponente is floor(ExpMaxF),
    bloque_valido_por_exponente(Bloque, Exponente),
    !, true.

bloque_valido_por_exponente(Bloque, Exp) :- Exp =<9 , between(2, 64, Bloque).
bloque_valido_por_exponente(Bloque, 10) :- between(4, 128, Bloque).
bloque_valido_por_exponente(Bloque, 11) :- between(8, 256, Bloque).
bloque_valido_por_exponente(Bloque, 12) :- between(16, 512, Bloque).
bloque_valido_por_exponente(Bloque, 13) :- between(16, 512, Bloque).
bloque_valido_por_exponente(Bloque, Exp) :- Exp >= 14, Min is 2 ** (Exp - 9), Max is 2 ** (Exp-4), between(Min, Max, Bloque).

nuevo_bloque_desbloqueado(Max, Desbloqueado) :-
    log_base_2(Max, ExpMax),
    ExpMaxF is floor(ExpMax), % uso el floor porque prolog me devuelve el log2(max) con decimal
    (
        ExpMaxF = 4 -> Desbloqueado = 8
    ;   ExpMaxF = 5 -> Desbloqueado = 16
    ;   ExpMaxF = 6 -> Desbloqueado = 32
    ;   ExpMaxF = 7 -> Desbloqueado = 64
    ;   (ExpMaxF >= 10, ExpMaxF < 13) -> Desbloqueado is 2**(ExpMaxF - 3)
    ;   ExpMaxF = 13 -> Desbloqueado = 512
    ;   ExpMaxF >= 14 -> Desbloqueado is 2 ** (ExpMaxF - 4)
    ).


shoot(Bloque, Columna, Grilla, NumCols, EffectsFinal) :-
    insertarBloque(Grilla, Bloque, Columna, NumCols, GrillaTiro),
    aplicar_gravedad(GrillaTiro, NumCols, GrillaDespuesTiro),
    posicion_caida(GrillaTiro, Columna, NumCols, PosCaida),
    verificar_combinaciones_cascada_inicial(GrillaDespuesTiro, NumCols, PosCaida, EfectosCascada),
    EffectsTemp = [effect(GrillaTiro, []), effect(GrillaDespuesTiro, []) | EfectosCascada],
    shoot_post_eliminacion(EffectsTemp, NumCols, EffectsFinal).

% Se realiza los efectos de un shoot si hubo alguna eliminacion.
shoot_post_eliminacion(Effects, NumCols, EffectsFinal) :-
    verificar_eliminacion(Effects, NumCols, EfectosConElim, HuboEliminacion),
    ( HuboEliminacion == true ->
        last(EfectosConElim, effect(GrillaDespuesElim, _)),
        % Buscar nuevas combinaciones después de la eliminación
        verificar_combinaciones_cascada(GrillaDespuesElim, NumCols, EfectosCascadaElim),
        append(EfectosConElim, EfectosCascadaElim, EffectsFinal)
    ;   EffectsFinal = Effects
    ).

verificar_combinaciones_cascada_inicial(Grilla, NumCols, PosCaida, [effect(GrillaCombinada, NuevosBloques), effect(GrillaDespuesGravedad, []) | RestoEfectos]) :-
    buscar_combinaciones_en_pos(Grilla, NumCols, PosCaida, Combinaciones),
    Combinaciones \= [],
    aplicar_combinaciones(Grilla, Combinaciones, NumCols, GrillaCombinada),
    bloques_creados(Combinaciones, NuevosBloques),
    aplicar_gravedad(GrillaCombinada, NumCols, GrillaDespuesGravedad),
    verificar_combinaciones_cascada(GrillaDespuesGravedad, NumCols, RestoEfectos).
verificar_combinaciones_cascada_inicial(Grilla, _, _, [effect(Grilla, [])]).

verificar_combinaciones_cascada(Grilla, NumCols, [effect(GrillaCombinada, NuevosBloques), effect(GrillaDespuesGravedad, []) | RestoEfectos]) :-
    buscar_combinaciones(Grilla, NumCols, Combinaciones),
    Combinaciones \= [],
    aplicar_combinaciones(Grilla, Combinaciones, NumCols, GrillaCombinada),
    bloques_creados(Combinaciones, NuevosBloques),
    aplicar_gravedad(GrillaCombinada, NumCols, GrillaDespuesGravedad),
    verificar_combinaciones_cascada(GrillaDespuesGravedad, NumCols, RestoEfectos).
verificar_combinaciones_cascada(_, _, []).

bloques_creados([], []).
bloques_creados([[_Tipo, _Posiciones, _Valor, NuevoValor | _] | Resto], [newBlock(NuevoValor) | RestoNB]) :-
    bloques_creados(Resto, RestoNB).

% Busca combinaciones que incluyan una posición específica
buscar_combinaciones_en_pos(Grilla, NumCols, Pos, CombinacionesFiltradas) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Max is Len - 1,
    findall([Tipo, Posiciones, Valor, NuevoValor, PosCentral],
        (between(0, Max, PosCentral),
         encontrar_combinacion_individual(Grilla, NumCols, NumFilas, Tipo, Posiciones, Valor, PosCentral),
         calcular_nuevo_valor(Tipo, Valor, NuevoValor),
         member(Pos, Posiciones)
        ),
        TodasCombinaciones),
    include([[_Tipo, _Posiciones, _Valor, _NuevoValor, PosCentral]]>>(PosCentral =:= Pos), TodasCombinaciones, Centradas),
    ( Centradas \= [] ->
        CombinacionesSinCentro = Centradas;
        CombinacionesSinCentro = TodasCombinaciones
    ),
    ordenar_por_prioridad(CombinacionesSinCentro, CombinacionesPriorizadas),
    filtrar_solapamientos(CombinacionesPriorizadas, CombinacionesFiltradas).

% Utilidad para encontrar la posición donde cayó o se combinó el bloque
posicion_caida(Grilla, Columna, NumCols, PosCaida) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    findall(Pos,
        (between(1, NumFilas, Fila),
         Index is (Fila - 1) * NumCols + (Columna - 1),
         nth0(Index, Grilla, V), number(V), V > 0, Pos = Index),
        Posiciones),
    ( Posiciones \= [] -> last(Posiciones, PosCaida)
    ; % Si la columna estaba llena y se combinó en la fila superior, devolver esa posición
      PosCaida is (0) * NumCols + (Columna - 1)
    ).

filtrar_solapamientos(Combinaciones, Filtradas) :-
    filtrar_solapamientos_aux(Combinaciones, [], Filtradas).

filtrar_solapamientos_aux([], _, []).
filtrar_solapamientos_aux([[Tipo, Pos, V, NV, C]|Resto], Ocupadas, Resultado) :-
    (   intersection(Pos, Ocupadas, []) ->
        append(Pos, Ocupadas, OcupadasNuevas),
        Resultado = [[Tipo, Pos, V, NV, C]|R1],
        filtrar_solapamientos_aux(Resto, OcupadasNuevas, R1)
    ;   filtrar_solapamientos_aux(Resto, Ocupadas, Resultado)
    ).

buscar_combinaciones(Grilla, NumCols, CombinacionesFiltradas) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Max is Len - 1,  
    
    findall([Tipo, Posiciones, Valor, NuevoValor, PosCentral],
        (between(0, Max, PosCentral),
         encontrar_combinacion_individual(Grilla, NumCols, NumFilas, Tipo, Posiciones, Valor, PosCentral),
         calcular_nuevo_valor(Tipo, Valor, NuevoValor)
        ),
        Combinaciones),
    ordenar_por_prioridad(Combinaciones, CombinacionesPriorizadas),
    filtrar_solapamientos(CombinacionesPriorizadas, CombinacionesFiltradas).

ordenar_por_prioridad(Combinaciones, Ordenadas) :-
    map_list_to_pairs(prioridad_comb, Combinaciones, Pairs),
    keysort(Pairs, OrdenadasPairs),
    pairs_values(OrdenadasPairs, Ordenadas).

prioridad_comb([Tipo, _, _, _, _], Prioridad) :- 
    prioridad(Tipo, Prioridad).

prioridad(t, 1).
prioridad(l, 2).
prioridad(linea3, 3).
prioridad(par, 4).


encontrar_combinacion_individual(Grilla, NumCols, NumFilas, Tipo, Posiciones, Valor, PosCentral) :-
    (   encontrar_combo_t_invertida(Grilla, NumCols, NumFilas, Posiciones, Valor, PosCentral), Tipo = t,!
    ;   encontrar_combo_l(Grilla, NumCols, NumFilas, Posiciones, Valor, PosCentral), Tipo = l,!
    ;   encontrar_combo_linea3(Grilla, NumCols, NumFilas, Posiciones, Valor, PosCentral), Tipo = linea3,!
    ;   encontrar_combo_par(Grilla, NumCols, NumFilas, Posiciones, Valor, PosCentral), Tipo = par
    ).

% --- PAR HORIZONTAL: [B, O] ---
encontrar_combo_par(Grilla, NumCols, NumFilas, [Izq, Centro], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Col > 1,
    Izq is (Fila - 1) * NumCols + (Col - 2),
    Izq >= 0, Izq < Len,
    nth0(Izq, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor).

% --- PAR HORIZONTAL: [O, B] ---
encontrar_combo_par(Grilla, NumCols, NumFilas, [Centro, Der], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Col < NumCols,
    Der is (Fila - 1) * NumCols + Col,
    Der >= 0, Der < Len,
    nth0(Der, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor).

% --- PAR VERTICAL: [B, O] ---
encontrar_combo_par(Grilla, NumCols, NumFilas, [Arriba, Centro], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila > 1,
    Arriba is (Fila - 2) * NumCols + (Col - 1),
    Arriba >= 0, Arriba < Len,
    nth0(Arriba, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor).

% --- PAR VERTICAL: [O, B] ---
encontrar_combo_par(Grilla, NumCols, NumFilas, [Centro, Abajo], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila < NumFilas,
    Abajo is Fila * NumCols + (Col - 1),
    Abajo >= 0, Abajo < Len,
    nth0(Abajo, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor).

encontrar_combo_t_invertida(Grilla, NumCols, NumFilas, [Arriba, Izq, Centro, Der], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila > 1, Col > 1, Col < NumCols,
    Arriba is (Fila - 2) * NumCols + (Col - 1),
    Izq is (Fila - 1) * NumCols + (Col - 2),
    Der is (Fila - 1) * NumCols + Col,
    Arriba >= 0, Arriba < Len,
    Izq >= 0, Izq < Len,
    Der >= 0, Der < Len,
    nth0(Arriba, Grilla, V1), number(V1), V1 > 0,
    nth0(Izq, Grilla, V2), number(V2), V2 =:= V1,
    nth0(Centro, Grilla, V3), number(V3), V3 =:= V1,
    nth0(Der, Grilla, V4), number(V4), V4 =:= V1,
    Valor = V1.

encontrar_combo_l(Grilla, NumCols, NumFilas, [Arriba, Centro, Izq], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila > 1, Col > 1,
    Arriba is (Fila - 2) * NumCols + (Col - 1),
    Izq is (Fila - 1) * NumCols + (Col - 2),
    Arriba >= 0, Arriba < Len,
    Izq >= 0, Izq < Len,
    nth0(Arriba, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor),
    nth0(Izq, Grilla, Valor).

% L hacia la derecha: Arriba, Centro, Derecha
encontrar_combo_l(Grilla, NumCols, NumFilas, [Arriba, Centro, Der], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila > 1, Col < NumCols,
    Arriba is (Fila - 2) * NumCols + (Col - 1),
    Der is (Fila - 1) * NumCols + Col,
    Arriba >= 0, Arriba < Len,
    Der >= 0, Der < Len,
    nth0(Arriba, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor),
    nth0(Der, Grilla, Valor).

% L hacia abajo-izquierda: Abajo, Centro, Izquierda
encontrar_combo_l(Grilla, NumCols, NumFilas, [Abajo, Centro, Izq], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila < NumFilas, Col > 1,  % Centro no puede estar en última fila ni primera columna
    Abajo is Fila * NumCols + (Col - 1),
    Izq is (Fila - 1) * NumCols + (Col - 2),
    Abajo >= 0, Abajo < Len,
    Izq >= 0, Izq < Len,
    nth0(Abajo, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor),
    nth0(Izq, Grilla, Valor).

% L hacia abajo-derecha: Abajo, Centro, Derecha
encontrar_combo_l(Grilla, NumCols, NumFilas, [Abajo, Centro, Der], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila < NumFilas, Col < NumCols,  % Centro no puede estar en última fila ni última columna
    Abajo is Fila * NumCols + (Col - 1),
    Der is (Fila - 1) * NumCols + Col,
    Abajo >= 0, Abajo < Len,
    Der >= 0, Der < Len,
    nth0(Abajo, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor),
    nth0(Der, Grilla, Valor).

% LÍNEA 3 HORIZONTAL: 
encontrar_combo_linea3(Grilla, NumCols, NumFilas, [Izq, Centro, Der], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Col > 1, Col < NumCols,
    Izq is (Fila - 1) * NumCols + (Col - 2),
    Der is (Fila - 1) * NumCols + Col,
    Izq >= 0, Izq < Len,
    Der >= 0, Der < Len,
    nth0(Izq, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Der, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor). % Centro es donde cae el bloque

% LÍNEA 3 VERTICAL: 
encontrar_combo_linea3(Grilla, NumCols, NumFilas, [Arriba, Centro, Abajo], Valor, Centro) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    Fila is (Centro // NumCols) + 1,
    Col is (Centro mod NumCols) + 1,
    Fila > 1, Fila < NumFilas,  % Centro no puede estar en primera ni última fila
    Arriba is (Fila - 2) * NumCols + (Col - 1),
    Abajo is Fila * NumCols + (Col - 1),
    Arriba >= 0, Arriba < Len,
    Abajo >= 0, Abajo < Len,
    nth0(Arriba, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Abajo, Grilla, Valor), number(Valor), Valor > 0,
    nth0(Centro, Grilla, Valor). 

calcular_nuevo_valor(t, Valor, NuevoValor):-
    NuevoValor is Valor * 8.
calcular_nuevo_valor(l, Valor, NuevoValor):-
    NuevoValor is Valor * 4.
calcular_nuevo_valor(linea3, Valor, NuevoValor):-
    NuevoValor is Valor * 4.
calcular_nuevo_valor(par, Valor, NuevoValor):-
    NuevoValor is Valor * 2.


limpiar_posiciones(Grilla, [], Grilla).
limpiar_posiciones(Grilla, [Pos|Resto], GrillaLimpia) :-
    reemplazar(Grilla, Pos, '-', GrillaTemp),
    limpiar_posiciones(GrillaTemp, Resto, GrillaLimpia).

aplicar_combinaciones(Grilla, [], _, Grilla).

aplicar_combinaciones(Grilla, [[_, Posiciones, _, NuevoValor, PosCentral]|Resto], NumCols, GrillaFinal) :-
    limpiar_posiciones(Grilla, Posiciones, GrillaLimpia),
    reemplazar(GrillaLimpia, PosCentral, NuevoValor, GrillaNueva),
    aplicar_combinaciones(GrillaNueva, Resto, NumCols, GrillaFinal).

aplicar_gravedad(Grilla, NumCols, GrillaConGravedad) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    aplicar_gravedad_columnas(1, NumCols, NumFilas, Grilla, GrillaConGravedad).

aplicar_gravedad_columnas(Col, NumCols, NumFilas, Grilla, GrillaFinal) :-
    Col =< NumCols,
    extraer_columna(Grilla, Col, NumCols, NumFilas, Columna),
    compactar_columna(Columna, ColumnaCompactada),
    insertar_columna(Grilla, Col, NumCols, NumFilas, ColumnaCompactada, GrillaTemp),
    Col1 is Col + 1,
    aplicar_gravedad_columnas(Col1, NumCols, NumFilas, GrillaTemp, GrillaFinal).

aplicar_gravedad_columnas(Col, NumCols, _, Grilla, Grilla) :- Col > NumCols.

% Extrae una columna como lista
extraer_columna(Grilla, Col, NumCols, NumFilas, Columna) :-
    findall(Elem,
        (between(1, NumFilas, Fila),
        Index is (Fila - 1) * NumCols + (Col - 1),
        nth0(Index, Grilla, Elem)),
        Columna).

compactar_columna(Columna, Compactada) :-
    include(number, Columna, Numeros),
    length(Columna, L),
    length(Numeros, LN),
    LGuiones is max(0, L - LN),
    length(Guiones, LGuiones),
    maplist(=('-'), Guiones), 
    append(Numeros, Guiones, Compactada).


insertar_columna(Grilla, Col, NumCols, NumFilas, Columna, GrillaNueva) :-
    insertar_columna_aux(Grilla, Col, NumCols, NumFilas, Columna, 0, GrillaNueva).

insertar_columna_aux([], _, _, _, _, _, []).
insertar_columna_aux([_|T], Col, NumCols, NumFilas, [C|CT], Index, [C|R]) :-
    ColActual is (Index mod NumCols) + 1,
    ColActual =:= Col,
    Index1 is Index + 1,
    insertar_columna_aux(T, Col, NumCols, NumFilas, CT, Index1, R).

insertar_columna_aux([H|T], Col, NumCols, NumFilas, Columna, Index, [H|R]) :-
    ColActual is (Index mod NumCols) + 1,
    ColActual =\= Col,
    Index1 is Index + 1,
    insertar_columna_aux(T, Col, NumCols, NumFilas, Columna, Index1, R).

insertar_columna_aux([H|T], Col, NumCols, NumFilas, [], Index, [H|R]) :-  
    Index1 is Index + 1,
    insertar_columna_aux(T, Col, NumCols, NumFilas, [], Index1, R).

insertarBloque(Grilla, Bloque, Columna, NumCols, NuevaGrilla) :-
    length(Grilla, Len),
    NumFilas is Len // NumCols,
    ( columna_llena(Grilla, Columna, NumCols, NumFilas) ->
        IndexInf is (NumFilas - 1) * NumCols + (Columna - 1), % Última fila de la columna
        nth0(IndexInf, Grilla, CeldaInf),
        ( number(CeldaInf), CeldaInf =:= Bloque ->
            NuevoValor is CeldaInf + Bloque,
            reemplazar(Grilla, IndexInf, NuevoValor, NuevaGrilla)
        ;   NuevaGrilla = Grilla
        )
    ;   insertar_desde_abajo(Grilla, Bloque, Columna, NumCols, 1, NumFilas, NuevaGrilla)
    ).

% Verifica si una columna está llena (no hay '-')
columna_llena(Grilla, Col, NumCols, NumFilas) :-
    IndexUltimaFila is (NumFilas - 1) * NumCols + (Col - 1),
    nth0(IndexUltimaFila, Grilla, Celda),
    Celda \= '-'.

insertar_desde_abajo(Grilla, Bloque, Col, NumCols, Fila, MaxFila, NuevaGrilla) :-
    Fila =< MaxFila,
    Index is (Fila - 1) * NumCols + (Col - 1),
    nth0(Index, Grilla, Celda),
    ( Celda == '-' ->
        reemplazar(Grilla, Index, Bloque, NuevaGrilla)
    ;   Fila1 is Fila + 1,
        insertar_desde_abajo(Grilla, Bloque, Col, NumCols, Fila1, MaxFila, NuevaGrilla)
    ).


reemplazar([_|T], 0, V, [V|T]).
reemplazar([H|T], I, V, [H|R]) :-
    I > 0,
    I1 is I - 1,
    reemplazar(T, I1, V, R).

% Devuelve la lista de bloques a eliminar según el nuevo máximo desbloqueado
bloques_a_eliminar(Max, Eliminados) :-
    log_base_2(Max, ExpMaxF),
    ExpMax is floor(ExpMaxF),
    findall(B, (
        ( member([Exp, B], [
            [10, 2],    
            [11, 4],  
            [12, 8],    
            [13, 8],    
            [14, 16] 
        ]), ExpMax >= Exp)
        ;
        ( ExpMax > 14, 
          between(14, ExpMax, E), 
          B is 2 ** (E - 10))
    ), Eliminados).


limpia_bloques_lista(Grilla, [], Grilla).
limpia_bloques_lista(Grilla, [E|Es], GrillaFinal) :-
    limpia_bloques(Grilla, E, GrillaTemp),
    limpia_bloques_lista(GrillaTemp, Es, GrillaFinal).

limpia_bloques([], _, []).
limpia_bloques([X|Xs], none, [X|Resto]) :- limpia_bloques(Xs, none, Resto).
limpia_bloques([X|Xs], Eliminado, ['-'|Resto]) :-
    number(X), X =:= Eliminado, !,
    limpia_bloques(Xs, Eliminado, Resto).
limpia_bloques([X|Xs], Eliminado, [X|Resto]) :-
    limpia_bloques(Xs, Eliminado, Resto).


verificar_eliminacion(Efectos, NumCols, EfectosFinales, HuboEliminacion) :-
    last(Efectos, effect(GrillaFinal, _)),
    buscar_mayor_lista(GrillaFinal, MaxBloque),
    bloques_a_eliminar(MaxBloque, Eliminados),
    ( Eliminados \= [] ->
        aplicar_eliminaciones_en_orden(GrillaFinal, Eliminados, NumCols, EfectosEliminados, GrillaDespuesElim),
        append(Efectos, EfectosEliminados, EfectosConElim),
        append(EfectosConElim, [effect(GrillaDespuesElim, [])], EfectosFinales),
        HuboEliminacion = true
    ;   EfectosFinales = Efectos,
        HuboEliminacion = false
    ).

% Aplica cada eliminación secuencialmente y genera un efecto por cada valor eliminado
aplicar_eliminaciones_en_orden(Grilla, [], _NumCols, [], Grilla).
aplicar_eliminaciones_en_orden(Grilla, [E|Es], NumCols, [effect(GrillaLimpia, [eliminado(E)])|RestoEfectos], GrillaFinal) :-
    limpia_bloques(Grilla, E, GrillaTemp),
    aplicar_gravedad(GrillaTemp, NumCols, GrillaLimpia),
    aplicar_eliminaciones_en_orden(GrillaLimpia, Es, NumCols, RestoEfectos, GrillaFinal).

game_over(Grid, Block, NumCols) :-
    \+ hay_jugada_valida(Grid, Block, NumCols).

hay_jugada_valida(Grid, Block, NumCols) :-
    length(Grid, Len),
    NumFilas is Len // NumCols,
    between(1, NumCols, Col),
    (
        
        \+ columna_llena(Grid, Col, NumCols, NumFilas)
    ;
        
        (columna_llena(Grid, Col, NumCols, NumFilas),
         IndexInf is (NumFilas - 1) * NumCols + (Col - 1),
         nth0(IndexInf, Grid, CeldaInf),
         number(CeldaInf),
         CeldaInf =:= Block)
    ),
    !.