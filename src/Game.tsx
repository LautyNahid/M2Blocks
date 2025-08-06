import { useEffect, useState } from 'react';
import PengineClient, { PrologTerm } from './PengineClient';
import Board from './Board';
import Block from './Block';
import { delay } from './util';

export type Grid = (number | "-")[];
interface EffectTerm extends PrologTerm {
  functor: "effect";
  args: [Grid, EffectInfoTerm[]];
}

type EffectInfoTerm = NewBlockTerm | PrologTerm;
interface NewBlockTerm extends PrologTerm {
  functor: "newBlock";
  args: [number];
}

function Game() {
  const [nextBlock, setNextBlock] = useState<number | null>(null);
  const [showNextBlock, setShowNextBlock] = useState<boolean>(false);
  const [boosterTimeLeft, setBoosterTimeLeft] = useState<number>(0);
  const [pengine, setPengine] = useState<any>(null);
  const [grid, setGrid] = useState<Grid | null>(null);
  const [numOfColumns, setNumOfColumns] = useState<number | null>(null);
  const [score, setScore] = useState<number>(0);
  const [shootBlock, setShootBlock] = useState<number | null>(null);
  const [waiting, setWaiting] = useState<boolean>(false);
  const [showCombo, setShowCombo] = useState(false);
  const [combo, setCombo] = useState(0);
  const [bloqueMaximo, setBloqueMaximo] = useState<number>(1024); // <-- Cambiado a 1024
  const [showMaxBlockMsg, setShowMaxBlockMsg] = useState<boolean>(false);
  const [nuevoMax, setNuevoMax] = useState<number | null>(null);
  const [eliminadoMsg, setEliminadoMsg] = useState<string | null>(null);
  const [showHints, setShowHints] = useState<boolean>(false);
  const [gameOver, setGameOver] = useState(false);
  const [bloqueMinEliminado, setBloqueMinEliminado] = useState<number>(0);


  const [hintsData, setHintsData] = useState<Array<{
    columna: number;
    totalCombinaciones: number;
    bloqueMaximoFormado: number;
    esJugadaValida: boolean;
  }> | null>(null);


  useEffect(() => {
    connectToPenginesServer();
  }, []);

   useEffect(() => {
    if (boosterTimeLeft > 0) {
      const timer = setTimeout(() => {
        setBoosterTimeLeft(boosterTimeLeft - 1);
      }, 1000);
      return () => clearTimeout(timer);
    } else if (boosterTimeLeft === 0 && showNextBlock) {
      setShowNextBlock(false);
    }
  }, [boosterTimeLeft, showNextBlock]);

  useEffect(() => {
    if (pengine) {
      initGame();
    }
  }, [pengine]);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create());
  }

  async function initGame() {
 const queryS = 'init(Grid, NumOfColumns), randomBlock(Grid, Block), (game_over(Grid, Block, NumOfColumns) -> GameOver = true ; GameOver = false), randomBlock(Grid, NextBlock)';
  const response = await pengine!.query(queryS);
  setGrid(response['Grid']);
  setShootBlock(response['Block']);
  setNextBlock(response['NextBlock']);
  setNumOfColumns(response['NumOfColumns']);
  
  // Checkeo de game over al principio
  if (response['GameOver']) {
    setGameOver(true);
  }
    setBloqueMaximo(8); // <-- Reinicia el máximo a 8 al iniciar
    setBloqueMinEliminado(0);
  }

  function activarBoosterNextBlock() {
    setShowNextBlock(true);
    setBoosterTimeLeft(30); 
  }


  async function handleLaneClick(lane: number) {
    if (waiting) return;

    if (showHints) {
      setShowHints(false);
      setHintsData(null);
    }

    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const queryS = `shoot(${shootBlock}, ${lane}, ${gridS}, ${numOfColumns}, Effects), last(Effects, effect(RGrid,_)), randomBlock(RGrid, Block), (game_over(RGrid, ${nextBlock}, ${numOfColumns}) -> GameOver = true ; GameOver = false), randomBlock(RGrid, NextBlock)`;
    setWaiting(true);
    const response = await pengine.query(queryS);

    if (response && evaluarGrillas(response['Effects'], grid, response['RGrid'])) {
      animateEffect(response['Effects']);
      setShootBlock(nextBlock);
      if (response['GameOver']) {
        setGameOver(true);
      }
      setNextBlock(response['NextBlock']);
    } else {
      setWaiting(false);
    }
  }

  // funcion que sirve para que no se pueda tirar a una columna llena en caso de que no sea el mismo bloque y se cambie el bloque de tiro
  function evaluarGrillas(effects: any, grid: Grid | null, rgrid: Grid | null): boolean {
    // Devuelve true si hay que continuar (aplicar efectos), false si no hay que hacer nada
    if (!effects || effects.length === 0) return false;
    if (grid && rgrid && JSON.stringify(grid) === JSON.stringify(rgrid)) return false;
    return true;
  }

  async function handleBotonJugada() {
    if (waiting || !numOfColumns || !grid || !shootBlock) return;

    if (showHints) {
      setShowHints(false);
      setHintsData(null);
      return;
    }

    setWaiting(true);

    try {
      const gridS = JSON.stringify(grid).replace(/"/g, '');
      const analisisColumnas = [];

      for (let lane = 1; lane <= numOfColumns; lane++) {
        try {
          const queryS = `shoot(${shootBlock}, ${lane}, ${gridS}, ${numOfColumns}, Effects)`;
          const response = await pengine.query(queryS, { chunk: 100 });


          let effects = null;
          if (Array.isArray(response)) {
            const lastResp = response[response.length - 1];
            effects = lastResp && lastResp['Effects'];
          } else if (response && response['Effects']) {
            effects = response['Effects'];
          }

          if (effects && effects.length > 0) {
            let totalCombinaciones = 0;
            let bloqueMaximoFormado = 0;

            for (const effect of effects) {
              const effectInfo = effect.args[1];
              for (const info of effectInfo) {
                if (info.functor === 'newBlock') {
                  totalCombinaciones++;  // Cada newBlock es un combo
                  const nuevoBloque = parseInt(info.args[0]);
                  if (nuevoBloque > bloqueMaximoFormado) {
                    bloqueMaximoFormado = nuevoBloque;
                  }
                }
              }
            }

            analisisColumnas.push({
              columna: lane,
              totalCombinaciones,
              bloqueMaximoFormado,
              esJugadaValida: true
            });
          } else {
            analisisColumnas.push({
              columna: lane,
              totalCombinaciones: 0,
              bloqueMaximoFormado: 0,
              esJugadaValida: effects !== null
            });
          }
        } catch (error) {
          console.error(`Error en análisis de columna ${lane}:`, error);
          analisisColumnas.push({
            columna: lane,
            totalCombinaciones: 0,
            bloqueMaximoFormado: 0,
            esJugadaValida: false
          });
        }
      }

      setHintsData(analisisColumnas);
      setShowHints(true);

    } catch (error) {
      console.error('Error general en análisis:', error);
    } finally {
      setWaiting(false);
    }
  }



  async function animateEffect(effects: EffectTerm[]) {
    let localCombo = 0;
    let lastGrid: Grid = grid!;
    let eliminados: number[] = [];
    
    for (const effect of effects) {
    for (const info of effect.args[1]) {
      if (info.functor === 'eliminado' && typeof info.args[0] === 'number' && info.args[0] > bloqueMinEliminado) {
        eliminados.push(info.args[0]);
      }
    }
  }
   if (eliminados.length > 0) {
      const maxEliminado = Math.max(...eliminados);
      setBloqueMinEliminado(prev => Math.max(prev, maxEliminado));
    }
  
    for (let i = 0; i < effects.length; i++) {
      const effect = effects[i];
      const [effectGrid, effectInfo] = effect.args;
      setGrid(effectGrid);
      lastGrid = effectGrid;
      let newCombo = false;

      for (const effectInfoItem of effectInfo) {
        const { functor, args } = effectInfoItem;
        if (functor === 'newBlock') {
          setScore(score => score + args[0]);
          localCombo += 1;
          newCombo = true;
        }
        
      }
      


      if (localCombo >= 2 && newCombo) {
        setCombo(localCombo);
        setShowCombo(false);
        setTimeout(() => setShowCombo(true), 10);
      }

      await delay(300);
    }
    setWaiting(false);

    if (localCombo >= 2) {
      setCombo(localCombo);
      setShowCombo(true);
      setTimeout(() => {
        setShowCombo(false);
        setCombo(0);
      }, 100);
    } else {
      setCombo(0);
      setShowCombo(false);
    }

    const maxActual = await obtenerMaximoEnGrilla(pengine, lastGrid);
    mostrarNuevoBloque(maxActual, eliminados);

    // Es una validacion en caso de que al eliminar un bloque, el siguiente bloque a tirar esté fuera del rango Ej: se forma 1024 y el proximo es 2
    if (pengine && nextBlock !== null) {
      await validarShootBlockSiguiente(pengine, lastGrid, nextBlock);
    }

  }
  async function validarShootBlockSiguiente(pengine: any, grid: Grid, shootBlock: number) {
    if (!(await verificarBloqueEnGrilla(pengine, grid, shootBlock))) {
      const newBlock = await getRandomBlock(pengine, grid);
      setShootBlock(newBlock);
    }
  }
  async function verificarBloqueEnGrilla(pengine: any, grid: Grid, block: number): Promise<boolean> {
    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const query = `bloque_valido(${block}, ${gridS})`;
    const response = await pengine.query(query);
    return !!(response);
  }

  async function getRandomBlock(pengine: any, grid: Grid): Promise<number> {
    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const query = `randomBlock(${gridS}, Block)`;
    const response = await pengine.query(query);
    return response['Block'];
  }




  async function mostrarNuevoBloque(maxActual: number, eliminados: number[]) {
  if (maxActual > bloqueMaximo && maxActual >= 8) {
    const query = `nuevo_bloque_desbloqueado(${maxActual}, NuevoBloque)`;
    const response = await pengine.query(query);

    if (response && response['NuevoBloque']) {
      setNuevoMax(response['NuevoBloque']);
      setShowMaxBlockMsg(true);

      setTimeout(() => {
        setShowMaxBlockMsg(false);
        setNuevoMax(null);
         
        // Mostrar carteles de eliminado SOLO si hubo eliminación y SOLO después del cartel
        if (eliminados.length > 0) {
          // Mostrar cada eliminado secuencialmente    
          eliminados.forEach((eliminado, index) => {
            setTimeout(() => {
              setEliminadoMsg(
      `<div class="eliminado-title">Se elimina el bloque</div>
       <div class="eliminado-value">${eliminado}</div>`
    );
              setTimeout(() => setEliminadoMsg(null), 1500);
            }, index * 1600); // 1.6 segundos entre cada mensaje
          });
        }
      }, 2000);
    }
    setBloqueMaximo(maxActual);
  }
}

  function handleRestart() {
    setGameOver(false);
    setScore(0);
    setCombo(0);
    setShowCombo(false);
    setBloqueMaximo(8);
    setNuevoMax(null);
    setShowMaxBlockMsg(false);
    setEliminadoMsg(null);
    setBloqueMinEliminado(0);
    initGame();
  }

  async function obtenerMaximoEnGrilla(pengine: any, grilla: Grid): Promise<number> {
    const gridS = JSON.stringify(grilla).replace(/"/g, '');
    const query = `buscar_mayor_lista(${gridS}, Max)`;
    const response = await pengine.query(query);
    return response && typeof response['Max'] === 'number' ? response['Max'] : 2;
  }

  function getComboColor(combo: number) {
    if (combo >= 6) return '#9C27B0'; // Violeta
    if (combo >= 5) return '#2196F3'; // Azul
    if (combo >= 4) return '#4CAF50'; // Verde
    if (combo >= 3) return '#FFEB3B'; // Amarillo
    return '#FF9800';                 // Naranja
  }

  if (grid === null) {
    return null;
  }
  return (
    <div className="game">
      {gameOver && (
        <div className="gameover-modal">
          <div className="gameover-modal-content">
            <h1>GAME OVER</h1>
            <div className="gameover-score">
              Puntaje: <b>{score}</b>
            </div>
            <button onClick={handleRestart} className="gameover-restart-btn">
              Reiniciar
            </button>
          </div>
        </div>
      )}
      <div className="header">
        <div className="score">{score}</div>
      </div>

      <div style={{ position: 'relative' }}>
        <Board
          grid={grid}
          numOfColumns={numOfColumns!}
          onLaneClick={handleLaneClick}
        />

        {showHints && hintsData && (
          <div className="hints-overlay">
            {hintsData.map((hint) => {
              const boardWidth = 100;
              const columnWidth = boardWidth / numOfColumns! - 1.5;
              const leftPosition = columnWidth * (hint.columna - 0.8) + columnWidth / 2;

              return (
                <div
                  key={hint.columna}
                  className={`hint-label ${!hint.esJugadaValida ? 'hint-llena' : hint.totalCombinaciones === 0 ? 'hint-x0' : 'hint-combo'}`
                  }
                  style={{
                    left: `${leftPosition}%`
                  }}
                >
                  {!hint.esJugadaValida ? (
                    <div>❌ LLENA</div>
                  ) : hint.totalCombinaciones === 0 ? (
                    <div>
                      <div>💥x0</div>
                    </div>
                  ) : (
                    <div>
                      <div>🔥x{hint.totalCombinaciones}</div>
                      <div style={{ fontSize: '8px', opacity: 0.9 }}>
                        Max: {hint.bloqueMaximoFormado}
                      </div>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>

     {eliminadoMsg && (
  <div 
    className="eliminado-msg"
    dangerouslySetInnerHTML={{ __html: eliminadoMsg }}
  />
)}

      {showMaxBlockMsg && nuevoMax !== null && (
        <div className="max-block-center">
          <div className="max-block-title">Nuevo bloque Maximo:</div>
          <div className="max-block-value">{nuevoMax}</div>
        </div>
      )}

      {showCombo && combo >= 2 && (
        <div
          className="combo-center"
          style={{
            fontSize: `${1 + combo * 0.5}em`,
            color: getComboColor(combo)
          }}
        >
          COMBO x{combo}
        </div>
      )}

      <div className='footer'>

        {showNextBlock && nextBlock && (
          <div className="footer-next-block">
            Siguiente ({boosterTimeLeft}s)
            <div className="block-next">
              <Block value={nextBlock} position={[0, 0]} />
            </div>
          </div>
        )}

        <button
          onClick={activarBoosterNextBlock}
          disabled={waiting || showNextBlock}
          className={`boton-booster${showNextBlock ? ' activo' : ''}`}
          title={showNextBlock ? `Activo (${boosterTimeLeft}s)` : "Mostrar siguiente bloque"}
        >
          {showNextBlock ? '✅' : '🔮'}
        </button>
        <div className='blockShoot' style={{
          display: 'flex',
          alignItems: 'center'
        }}>
          <Block value={shootBlock!} position={[0, 0]} />
        </div>

        <div style={{ display: 'flex', gap: '10px' }}>
          <button
            onClick={handleBotonJugada}
            disabled={waiting || !numOfColumns || !grid || !shootBlock}
            className={`boton-pista${showHints ? ' hints' : ''}`}
            title={showHints ? "Ocultar pistas" : "Mostrar pistas"}
          >
            {waiting ? '⌛' : '🔍'}
          </button>
        </div>
      </div>
    </div>
  );
}

export default Game;