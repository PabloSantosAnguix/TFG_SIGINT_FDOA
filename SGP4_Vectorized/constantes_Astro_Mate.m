%==========================================================================
%
% Función constantes_Astro_Mate:
%
% Definición de constantes astronómicas y matemáticas.
%--------------------------------------------------------------------------
% Creado por:            2022/05/18   Meysam Mahooti
% Última modificación:   2026/05/14   Pablo Santos
%
%==========================================================================

function constante = constantes_Astro_Mate()

    % Constantes matemáticas:
    constante.pi2       = 2*pi;                  % 2pi
    constante.Rad       = pi/180;                % Radianes por grado
    constante.Deg       = 180/pi;                % Grados per radianes
    constante.Arcs      = 3600*180/pi;           % Segundos de arco por radián
    
    % General:
    constante.MJD_J2000 = 51544.5;               % Fecha Juliana Modificada de J2000
    constante.T_B1950   = -0.500002108;          % Epoch B1950
    constante.C         = 299792457.999999984;   % Velocidad de la luz en el vacío, [m/s]; DE440
    constante.AU        = 149597870699.999988;   % Astronomical Unit [m]; DE440
    
    % Parámetros físicos de la Tierra, Sol y Luna:
    
    % Radio ecuatorial y achatamiento:
    constante.SemiejeMayor = 6378137;            % [m], En el World Geodetic System 1984 (WGS84), el semieje mayor (radio ecuatorial) de la Tierra
    constante.SemiejeMenor = 6356752.314245179;  % [m], En el World Geodetic System 1984 (WGS84), el semieje menor (radio polar) de la Tierra
    constante.Achatamiento = (constante.SemiejeMayor-constante.SemiejeMenor) / constante.SemiejeMayor; % En el World Geodetic System 1984 (WGS84), Achatamiento (Flattening) de la Tierra
    constante.R_Sun     = 696000.0e3;            % Radio del Sol [m];    DE440
    constante.R_Moon    = 1738.0e3;              % Radio de la Luna [m]; DE440
    
    % Rotación de la Tierra (derivada del GMST en J2000; difiere del período inercial debido a la precesión):
    constante.omega_Earth = 15.04106717866910/3600*constante.Rad;  % [rad/s]; WGS-84
    
    % Coeficientes gravitacionales:
    constante.GM_Earth   = 398600.4415e9;         			       % [m^3/s^2]; GGM03C & GGM03S
    constante.GM_Sun     = 132712440041.279419e9; 			       % [m^3/s^2]; DE440
    constante.GM_Moon    = constante.GM_Earth/81.3005682214972154; % [m^3/s^2]; DE440
    constante.GM_Mercury = 22031.868551e9; 		  			       % [m^3/s^2]; DE440
    constante.GM_Venus   = 324858.592000e9;       			       % [m^3/s^2]; DE440
    constante.GM_Mars    = 42828.375816e9;	      			       % [m^3/s^2]; DE440
    constante.GM_Jupiter = 126712764.100000e9;    			       % [m^3/s^2]; DE440
    constante.GM_Saturn  = 37940584.841800e9;     			       % [m^3/s^2]; DE440
    constante.GM_Uranus  = 5794556.400000e9;      			       % [m^3/s^2]; DE440
    constante.GM_Neptune = 6836527.100580e9;      			       % [m^3/s^2]; DE440
    constante.GM_Pluto   = 975.500000e9;	      			       % [m^3/s^2]; DE440
    
    % Presión de radiación solar a 1 AU (Astronomical Unit):
    constante.P_Sol = 1367/constante.C; % [N/m^2] (1367 W/m^2); IERS
    
end