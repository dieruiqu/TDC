clc;
clear;
close all;

% --- Parámetros de configuración ---
BASE  = 10;   % Cambia aquí la base del árbol (2, 3, 4, 6, etc.)
TAPS  = 287;
UP_TO = 55;

% Función de cambio de base para el logaritmo
logB = @(x, b) log(x) / log(b);

DEPTH  = ceil(logB(TAPS, BASE));
CHUNKS = zeros(DEPTH, 1);
MODS   = zeros(DEPTH, 1);

% Inicialización del nivel 1
CHUNKS(1) = ceil(TAPS / BASE);
MODS(1)   = mod(TAPS, BASE);

% Cadena de acarreos / Vector de entrada
CARRY4_chain = zeros(TAPS, 1);
CARRY4_chain(1:UP_TO) = 1;

treeArrays = cell(1, DEPTH);
treeArrays{1} = zeros(CHUNKS(1), 1);

% Cálculo de dimensiones e historial por nivel
for i = 2:DEPTH
    CHUNKS(i) = ceil(CHUNKS(i-1) / BASE);
    MODS(i)   = mod(CHUNKS(i-1), BASE);
    treeArrays{i} = zeros(CHUNKS(i), 1);
end

% --- Generación del Árbol N-ario ---
for i = 1:DEPTH
    % Seleccionar el vector fuente para la etapa actual
    if i == 1
        source = CARRY4_chain;
    else
        source = treeArrays{i-1};
    end
    
    num_elements_prev = length(source);
    
    for k = 1:CHUNKS(i)
        % Rangos de índices que entran a este nodo 'k'
        idx_start = (k - 1) * BASE + 1;
        idx_end   = min(k * BASE, num_elements_prev); % Controla el desborde en elementos sobrantes/impares
        
        % Suma todos los elementos correspondientes a la ventana de la BASE
        treeArrays{i}(k) = sum(source(idx_start:idx_end));
    end
end

% --- Verificación de Resultados ---
fprintf('UP_TO:  %d\n', UP_TO);
fprintf('Res:    %d\n', treeArrays{DEPTH}(1));
fprintf('Equal?: %d\n', UP_TO == treeArrays{DEPTH}(1));