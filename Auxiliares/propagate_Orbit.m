%==========================================================================
%
% Función propagate_Orbit:
%
% Función que crea los vectores de posición y velocidad de un satélite en 
% base a tsince, tleStruct, MJDEpoch, OutputCoordinateFrame y constante.
%--------------------------------------------------------------------------
% Se tomó como referencia la función test_sgp4.m de Meysam Mahooti, 
% modificando esta casi por completo.
% Creado y modificado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - posiciones
%   - velocidades
% ------
% OUTPUTS:
% ------
%   - vectorTiempoOrbita
%   - tleStruct
%   - MJDEpoch
%   - sistemaCoordenadasSalida
%   - constante
%
%==========================================================================


function [posiciones,velocidades] = propagate_Orbit(vectorTiempoOrbita, tleStruct, MJDEpoch, sistemaCoordenadasSalida, constante)

    [rteme, vteme] = sgp4(vectorTiempoOrbita, tleStruct);
    load nut80.dat;
    % Lectura de los parámetros de orientación de la Tierra (EOP)
    fid = fopen('EOP-All.txt','r');
    %  ----------------------------------------------------------------------------------------------------
    % |  Date    MJD      x         y       UT1-UTC      LOD       dPsi    dEpsilon     dX        dY    DAT
    % |(0h UTC)           "         "          s          s          "        "          "         "     s 
    %  ----------------------------------------------------------------------------------------------------
    while ~feof(fid)
        tline = fgetl(fid);
        k = strfind(tline,'NUM_OBSERVED_POINTS');
        if (k == 1)
            numrecsobs = str2double(tline(21:end));
            % tline = fgetl(fid);
            fgetl(fid);
            eopdata = zeros(13, numrecsobs);
            for i=1:numrecsobs
                eopdata(:,i) = fscanf(fid,'%i %d %d %i %f %f %f %f %f %f %f %f %i',[13 1]);
            end
            for i=1:4
                tline = fgetl(fid);
            end
            numrecspred = str2double(tline(22:end));
            % tline = fgetl(fid);
            fgetl(fid);
            for i=numrecsobs+1:numrecsobs+numrecspred
                eopdata(:,i) = fscanf(fid,'%i %d %d %i %f %f %f %f %f %f %f %f %i',[13 1]);
            end
            break
        end
    end
    fclose(fid);
    
    num = length(vectorTiempoOrbita);
    reci = zeros(3,num);
    veci = zeros(3,num);
    recef = zeros(3,num);
    vecef = zeros(3,num);
    rtod = zeros(3,num);
    vtod = zeros(3,num);
    
    
    if sistemaCoordenadasSalida == "fixed-frame"
        for i = 1:num
            MJDaUTC = MJDEpoch+vectorTiempoOrbita(i)/1440;
            % Earth Orientation Parameters
            [xPole,yPole,UT1aUTC,LOD,~,~,~,~,TAIaUTC] = IERS(eopdata, MJDaUTC, 'l', constante);
            [~,~,~,diferenciaTTaUTC,~] = timediff(UT1aUTC,TAIaUTC);
            MJDaUT1 = MJDaUTC + UT1aUTC/86400;
            MJDaTT  = MJDaUTC + diferenciaTTaUTC/86400;
            T = (MJDaTT-constante.MJD_J2000)/36525;
            [recef(:,i),vecef(:,i)] = teme2ecef(rteme(:,i),vteme(:,i),T,MJDaUT1+2400000.5,LOD,xPole,yPole,2);
        end
        % Sistema True Equator Mean Equinox system, (TEME) a sistema Earth-centered-Earth-Fixed (ECEF).
        posiciones = recef .* 1000;
        velocidades = vecef .* 1000;
    elseif sistemaCoordenadasSalida == "eci"
        for i = 1:num
            MJDaUTC = MJDEpoch+vectorTiempoOrbita(i)/1440;
            % Earth Orientation Parameters
            [~,~,UT1aUTC,~,dpsi,deps,~,~,TAIaUTC] = IERS(eopdata, MJDaUTC, 'l', constante);
            [~,~,~,diferenciaTTaUTC,~] = timediff(UT1aUTC,TAIaUTC);
            MJDaTT  = MJDaUTC + diferenciaTTaUTC/86400;
            T = (MJDaTT-constante.MJD_J2000)/36525;
            [reci(:,i),veci(:,i)] = teme2eci(rteme(:,i),vteme(:,i),T,dpsi,deps, nut80);
        end
        % Sistema True Equator Mean Equinox system, (TEME) a sistema mean equator mean equinox (j2000).
        posiciones = reci .* 1000;
        velocidades = veci .* 1000;
    elseif sistemaCoordenadasSalida == "true-of-date"
        for i = 1:num
            MJDaUTC = MJDEpoch+vectorTiempoOrbita(i)/1440;
            % Earth Orientation Parameters
            [xPole,yPole,UT1aUTC,LOD,dpsi,deps,~,~,TAIaUTC] = IERS(eopdata, MJDaUTC, 'l', constante);
            [~,~,~,diferenciaTTaUTC,~] = timediff(UT1aUTC,TAIaUTC);
            MJDaUT1 = MJDaUTC + UT1aUTC/86400;
            MJDaTT  = MJDaUTC + diferenciaTTaUTC/86400;
            T = (MJDaTT-constante.MJD_J2000)/36525;
            [rtod(:,i), vtod(:,i)] = ecef2tod(recef(:,i),vecef(:,i),T,MJDaUT1+2400000.5,LOD,xPole,yPole,2,dpsi,deps, nut80);
        end
        % Sistema True Equator Mean Equinox system, (TEME) a sistema True-Of-Date (TOD).
        posiciones = recef .* 1000;
        velocidades = vecef .* 1000;
    end
    
end