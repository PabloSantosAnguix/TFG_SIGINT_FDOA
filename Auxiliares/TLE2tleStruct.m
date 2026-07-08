%==========================================================================
%
% Función TLE2tleStruct:
%
% Función que crea el tleStruct, MJDEpoch y tiempo de archivoTLE y
% vectorTiempoOrbita
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - archivoTLE
%   - vectorTiempoOrbita
% ------
% OUTPUTS:
% ------
%   - tleStruct
%   - MJDEpoch
%   - tiempo
%
%==========================================================================


function [tleStruct, MJDEpoch, tiempo] = TLE2tleStruct(archivoTLE, vectorTiempoOrbita)
    ge = 398600.8; % Constante gravitacional de la Tierra [km^3/s^2]
    dosPi = 2*pi;
    MinutosPorDia = 1440;
    MinutosPorDiaCuadrado = (MinutosPorDia * MinutosPorDia);
    MinutosPorDiaCubo = (MinutosPorDia * MinutosPorDiaCuadrado);

    % Se cuentan las líneas del archivo TLE
    % Se abre el archivo:
    fid = fopen(archivoTLE, 'r');
    % Se cuentan las líneas:
    numeroLineas = 0;
    tline = fgetl(fid);
    while ischar(tline)
      tline = fgetl(fid);
      numeroLineas = numeroLineas + 1;
    end
    % Se cierra el archivo abierto:
    fclose(fid);

    % Se abre el archivo TLE y lectura de sus elementos:
    fid = fopen(archivoTLE, 'r');
    if numeroLineas == 3
        % Existe nombre en el TLE
        tline = fgetl(fid);
        Name = convertCharsToStrings(deblank(tline(1:24)));
        tleStruct.Name = Name;
    end
    
    % Lectura de la primera línea:
    tline = fgetl(fid);
    SatelliteCatalogNumber = str2double(tline(3:7));      	                % Catalog Number (NORAD)
    ElsetClassification = convertCharsToStrings(tline(8));			        % Security Classification
    InternationalDesignator = convertCharsToStrings(deblank(tline(10:17))); % International designator
    Year = str2double(tline(19:20));               % Year
    DoY  = str2double(tline(21:32));               % Day of year
    Epoch = str2double(tline(19:32));              % Epoch
    TD1   = str2double(tline(34:43));              % first time derivative
    TD2   = str2double(tline(45:50));              % 2nd Time Derivative
    ExTD2 = str2double(tline(51:52));              % Exponent of 2nd Time Derivative
    BStar = str2double(tline(54:59));              % Bstar/drag Term
    ExBStar = str2double(tline(60:61));            % Exponent of Bstar/drag Term
    BStar = BStar*1e-5*10^ExBStar;
    EphemerisType = tline(63);                     % Ephemeris Type
    ElementNumber = str2double(tline(65:end));     % Element Number
    
    % Lectura de la segunda línea:
    tline = fgetl(fid);
    Inclination = str2double(tline(9:16));                     % Orbit Inclination (degrees)
    RightAscensionOfAscendingNode = str2double(tline(18:25));  % Right Ascension of Ascending Node (degrees)
    Eccentricity = str2double(strcat('0.',tline(27:33)));      % Eccentricity
    ArgumentOfPeriapsis = str2double(tline(35:42));            % Argument of Perigee (degrees)
    MeanAnomaly = str2double(tline(44:51));                    % Mean Anomaly (degrees)
    MeanMotion = str2double(tline(53:63));                     % Mean Motion
    SemiMajorAxis = (ge/(MeanMotion*2*pi/86400)^2 )^(1/3);     % Semi Major Axis (km)
    RevolutionNumber = str2double(tline(65:end));              % Revolution Number at Epoch
    
    % Se cierra el archivo abierto:
    fclose(fid);
    tleStruct.Epoch = Epoch;
    tleStruct.SatelliteCatalogNumber = SatelliteCatalogNumber;
    tleStruct.InternationalDesignator = InternationalDesignator;
    tleStruct.ElsetClassification = ElsetClassification; % Casi siempre 'U'
    tleStruct.RevolutionNumber = RevolutionNumber;
    tleStruct.EphemerisType = EphemerisType;
    tleStruct.MeanAnomaly = MeanAnomaly * (pi/180);
    tleStruct.RightAscensionOfAscendingNode = RightAscensionOfAscendingNode * (pi/180);
    tleStruct.ArgumentOfPeriapsis = ArgumentOfPeriapsis * (pi/180);
    tleStruct.Inclination = Inclination * (pi/180);
    tleStruct.Eccentricity = Eccentricity;
    tleStruct.MeanMotion = MeanMotion * dosPi / MinutosPorDia;
    tleStruct.xndt2o = TD1 * dosPi / MinutosPorDiaCuadrado;
    tleStruct.xndd6o = TD2 * 10^ExTD2 * dosPi / MinutosPorDiaCubo;
    tleStruct.BStar = BStar;
    tleStruct.SemiMajorAxis = SemiMajorAxis;
    tleStruct.ElementNumber = ElementNumber;
    
    if (Year < 57)
        Year = Year + 2000;
    else
        Year = Year + 1900;
    end
    [mon,day,hr,minute,sec] = days2mdh(Year,DoY);
    MJDEpoch = Mjday(Year,mon,day,hr,minute,sec);
    tiempo = datetime(MJDEpoch + vectorTiempoOrbita/1440, 'ConvertFrom','modifiedjuliandate', 'TimeZone','UTC');
    
end