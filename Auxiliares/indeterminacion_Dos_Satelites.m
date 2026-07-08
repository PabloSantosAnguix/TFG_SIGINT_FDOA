%==========================================================================
%
% Función indeterminacion_Dos_Satelites:
%
% Función que resuelve la indeterminación entre el 
% punto real y espejo utilizando dos satélites.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - completoSat1
%   - ECEFPosible1Sat1
%   - ECEFPosible2Sat1
%   - f1Sat1
%   - f2Sat1
%   - conteoPunto1Sat1
%   - completoSat2
%   - ECEFPosible1Sat2
%   - ECEFPosible2Sat2
%   - f1Sat2
%   - f2Sat2
%   - conteoPunto1Sat2
%   - emisorECEF
%   - constante
% ------
% OUTPUTS:
% ------
%   - distanciaFinal1
%   - distanciaFinal2
%   - g1
%   - g2
%   - ECEFDecididoFinal
%   - ECEFNoDecidioFinal
%   - ECEFDecididoFinalOriginal
%   - ECEFNoDecididoFinalOriginal
%   - distanciaDecididaFinal
%   - equivocacion
%
%==========================================================================

function [distanciaFinal1, distanciaFinal2, g1, g2, ECEFDecididoFinal, ECEFNoDecidioFinal, ECEFDecididoFinalOriginal, ECEFNoDecididoFinalOriginal, distanciaDecididaFinal, equivocacion] = ...
    indeterminacion_Dos_Satelites(completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1, completoSat2, ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2, emisorECEF, constante)
    
    % Inicialización de variables:
    equivocacion = false;
    distanciaFinal1 = 0;
    distanciaFinal2 = 0;

    % Se han encontrado los dos puntos posibles para Sat1 y Sat2:
    if completoSat1 && completoSat2
        
        % Cálculo de las distancias entre todos los 4 puntos:
        distanciaAux1 = norm(ECEFPosible1Sat1 - ECEFPosible1Sat2);
        distanciaAux2 = norm(ECEFPosible1Sat1 - ECEFPosible2Sat2);
        distanciaAux3 = norm(ECEFPosible2Sat1 - ECEFPosible1Sat2);
        distanciaAux4 = norm(ECEFPosible2Sat1 - ECEFPosible2Sat2);

        % Se ordenan de menor a mayor:
        ordenados4 = sort([distanciaAux1, distanciaAux2, distanciaAux3, distanciaAux4]);

        % En base a la distancia se eligen los dos puntos posibles:
        if ordenados4(1) == distanciaAux1
            ECEFPosible1 = ECEFPosible1Sat1;
            ECEFPosible2 = ECEFPosible1Sat2;
            f1 = f1Sat1;
            f2 = f1Sat2;
        elseif ordenados4(1) == distanciaAux2
            ECEFPosible1 = ECEFPosible1Sat1;
            ECEFPosible2 = ECEFPosible2Sat2;
            f1 = f1Sat1;
            f2 = f2Sat2;
        elseif ordenados4(1) == distanciaAux3
            ECEFPosible1 = ECEFPosible2Sat1;
            ECEFPosible2 = ECEFPosible1Sat2;
            f1 = f2Sat1;
            f2 = f1Sat2;
        elseif ordenados4(1) == distanciaAux4
            ECEFPosible1 = ECEFPosible2Sat1;
            ECEFPosible2 = ECEFPosible2Sat2;
            f1 = f2Sat1;
            f2 = f2Sat2;
        end

        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1 - emisorECEF);
        distanciaFinal2 = norm(ECEFPosible2 - emisorECEF);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = abs(f1(end));
        g2 = abs(f2(end));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1;
            ECEFNoDecidioFinal = ECEFPosible2;
            ECEFDecididoFinalOriginal = ECEFPosible1;
            ECEFNoDecididoFinalOriginal = ECEFPosible2;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible2;
            ECEFNoDecidioFinal = ECEFPosible1;
            ECEFDecididoFinalOriginal = ECEFPosible2;
            ECEFNoDecididoFinalOriginal = ECEFPosible1;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
    
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF
    
        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm(ECEFDecididoFinal - emisorECEF);
    
    % Para Sat1 se han encontrado los dos puntos pero para Sat2 sólo uno:  
    elseif (completoSat1 && conteoPunto1Sat2 > 0)
        
        % Cálculo de las distancias:
        distanciaAux1 = norm(ECEFPosible1Sat1 - ECEFPosible1Sat2);
        distanciaAux2 = norm(ECEFPosible2Sat1 - ECEFPosible1Sat2);
        ordenados4 = sort([distanciaAux1, distanciaAux2]);

        % Se elige el punto de menor distancia:
        if ordenados4(1) == distanciaAux1
            ECEFPosible1 = ECEFPosible1Sat1;
            ECEFPosible2 = ECEFPosible1Sat2;
            f1 = f1Sat1;
            f2 = f1Sat2;
        elseif ordenados4(1) == distanciaAux2
            ECEFPosible1 = ECEFPosible2Sat1;
            ECEFPosible2 = ECEFPosible1Sat2;
            f1 = f2Sat1;
            f2 = f1Sat2;
        end

        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1 - emisorECEF);
        distanciaFinal2 = norm(ECEFPosible2 - emisorECEF);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = abs(f1(end));
        g2 = abs(f2(end));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1;
            ECEFNoDecidioFinal = ECEFPosible2;
            ECEFDecididoFinalOriginal = ECEFPosible1;
            ECEFNoDecididoFinalOriginal = ECEFPosible2;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible2;
            ECEFNoDecidioFinal = ECEFPosible1;
            ECEFDecididoFinalOriginal = ECEFPosible2;
            ECEFNoDecididoFinalOriginal = ECEFPosible1;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF

        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm(ECEFDecididoFinal - emisorECEF);

    % Para Sat2 se han encontrado los dos puntos pero para Sat1 sólo uno:
    elseif (completoSat2 && conteoPunto1Sat1 > 0)
        
        % Cálculo de las distancias:
        distanciaAux1 = norm(ECEFPosible1Sat1 - ECEFPosible1Sat2);
        distanciaAux2 = norm(ECEFPosible1Sat1 - ECEFPosible2Sat2);
        ordenados4 = sort([distanciaAux1, distanciaAux2]);

        % Se elige el punto de menor distancia:
        if ordenados4(1) == distanciaAux1
            ECEFPosible1 = ECEFPosible1Sat1;
            ECEFPosible2 = ECEFPosible1Sat2;
            f1 = f1Sat1;
            f2 = f1Sat2;
        elseif ordenados4(1) == distanciaAux2
            ECEFPosible1 = ECEFPosible1Sat1;
            ECEFPosible2 = ECEFPosible2Sat2;
            f1 = f1Sat1;
            f2 = f2Sat2;
        end

        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1 - emisorECEF);
        distanciaFinal2 = norm(ECEFPosible2 - emisorECEF);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = abs(f1(end));
        g2 = abs(f2(end));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1;
            ECEFNoDecidioFinal = ECEFPosible2;
            ECEFDecididoFinalOriginal = ECEFPosible1;
            ECEFNoDecididoFinalOriginal = ECEFPosible2;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible2;
            ECEFNoDecidioFinal = ECEFPosible1;
            ECEFDecididoFinalOriginal = ECEFPosible2;
            ECEFNoDecididoFinalOriginal = ECEFPosible1;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
    
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF
    
        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm([ECEFDecididoFinal(1) - emisorECEF(1), ECEFDecididoFinal(2) - emisorECEF(2), ECEFDecididoFinal(3) - emisorECEF(3)]);
    
    % Sólo se han encontrado dos puntos de Sat1:
    elseif completoSat1
        
        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm([ECEFPosible1Sat1(1) - emisorECEF(1), ECEFPosible1Sat1(2) - emisorECEF(2), ECEFPosible1Sat1(3) - emisorECEF(3)]);
        distanciaFinal2 = norm([ECEFPosible2Sat1(1) - emisorECEF(1), ECEFPosible2Sat1(2) - emisorECEF(2), ECEFPosible2Sat1(3) - emisorECEF(3)]);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = sqrt(mean(f1Sat1(end).^2));
        g2 = sqrt(mean(f2Sat1(end).^2));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1Sat1;
            ECEFNoDecidioFinal = ECEFPosible2Sat1;
            ECEFDecididoFinalOriginal = ECEFPosible1Sat1;
            ECEFNoDecididoFinalOriginal = ECEFPosible2Sat1;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible2Sat1;
            ECEFNoDecidioFinal = ECEFPosible1Sat1;
            ECEFDecididoFinalOriginal = ECEFPosible2Sat1;
            ECEFNoDecididoFinalOriginal = ECEFPosible1Sat1;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF

        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm(ECEFDecididoFinal - emisorECEF);

        % Se proyecta el punto no decidido como ayuda para determinar si ha
        % habido equivocación a la hora de elegir entre Real-Espejo:
        auxiliarECEFNoDecididoFinal = eceftolatlonalt(ECEFNoDecidioFinal, constante);           % [lat lon alt]
        auxiliarECEFNoDecididoFinal(3) = 0;                                                     % Forzar la altura a 0 m
        auxiliarECEFNoDecididoFinal = latlonalttoecef(auxiliarECEFNoDecididoFinal, constante);  % Se regresa a ECEF

        % Si distancia real emisor - emisor decidido > distancia espejo decidido - real emisor: Error.
        if norm(ECEFDecididoFinal - emisorECEF) > norm(auxiliarECEFNoDecididoFinal - emisorECEF)
            % Equivocación al clasificar:
            equivocacion = true;
        else
            % Acierto al clasificar:
            equivocacion = false;
        end

    % Sólo se han encontrado dos puntos de Sat2:
    elseif completoSat2
        
        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1Sat2 - emisorECEF);
        distanciaFinal2 = norm(ECEFPosible2Sat2 - emisorECEF);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = abs(f1Sat2(end));
        g2 = abs(f2Sat2(end));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1Sat2;
            ECEFNoDecidioFinal = ECEFPosible2Sat2;
            ECEFDecididoFinalOriginal = ECEFPosible1Sat2;
            ECEFNoDecididoFinalOriginal = ECEFPosible2Sat2;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible2Sat2;
            ECEFNoDecidioFinal = ECEFPosible1Sat2;
            ECEFDecididoFinalOriginal = ECEFPosible2Sat2;
            ECEFNoDecididoFinalOriginal = ECEFPosible1Sat2;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF

        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm([ECEFDecididoFinal(1) - emisorECEF(1), ECEFDecididoFinal(2) - emisorECEF(2), ECEFDecididoFinal(3) - emisorECEF(3)]);
        
        % Se proyecta el punto no decidido como ayuda para determinar si ha
        % habido equivocación a la hora de elegir entre Real-Espejo:
        auxiliarECEFNoDecididoFinal = eceftolatlonalt(ECEFNoDecidioFinal, constante);           % [lat lon alt]
        auxiliarECEFNoDecididoFinal(3) = 0;                                                     % Forzar la altura a 0 m
        auxiliarECEFNoDecididoFinal = latlonalttoecef(auxiliarECEFNoDecididoFinal, constante);  % Se regresa a ECEF

        % Si distancia real emisor - emisor decidido > distancia espejo decidido - real emisor: Error.
        if norm(ECEFDecididoFinal - emisorECEF) > norm(auxiliarECEFNoDecididoFinal - emisorECEF)
            % Equivocación al clasificar:
            equivocacion = true;
        else
            % Acierto al clasificar:
            equivocacion = false;
        end

    % Sólo se han encontrado un punto de Sat1 y un punto de Sat2:
    elseif conteoPunto1Sat1 > 0 && conteoPunto1Sat2 > 0
        
        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1Sat1 - emisorECEF);
        distanciaFinal2 = norm(ECEFPosible1Sat2 - emisorECEF);
        
        % Cálculo de "g" y elección de menor "g":
        g1 = abs(f1Sat1(end));
        g2 = abs(f1Sat2(end));

        if g1 < g2
            % Error residual de Doppler del punto 1 es menor frente al
            % punto 2, por lo que se selecciona el punto 1:
            ECEFDecididoFinal = ECEFPosible1Sat1;
            ECEFNoDecidioFinal = ECEFPosible1Sat2;
            ECEFDecididoFinalOriginal = ECEFPosible1Sat1;
            ECEFNoDecididoFinalOriginal = ECEFPosible1Sat2;
        else
            % Error residual de Doppler del punto 2 es menor frente al
            % punto 1, por lo que se selecciona el punto 2:
            ECEFDecididoFinal = ECEFPosible1Sat2;
            ECEFNoDecidioFinal = ECEFPosible1Sat1;
            ECEFDecididoFinalOriginal = ECEFPosible1Sat2;
            ECEFNoDecididoFinalOriginal = ECEFPosible1Sat1;
        end

        % Finalmente se pone el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF

        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm([ECEFDecididoFinal(1) - emisorECEF(1), ECEFDecididoFinal(2) - emisorECEF(2), ECEFDecididoFinal(3) - emisorECEF(3)]);
    
    % Sólo se ha encontrado un punto del Sat2:
    elseif conteoPunto1Sat2 > 0
        
        ECEFDecididoFinal = ECEFPosible1Sat2;
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF
        distanciaDecididaFinal = norm([ECEFDecididoFinal(1) - emisorECEF(1), ECEFDecididoFinal(2) - emisorECEF(2), ECEFDecididoFinal(3) - emisorECEF(3)]);
        g1 = abs(f1Sat2(end));
        g2 = NaN;
        ECEFDecididoFinalOriginal = ECEFPosible1Sat2;
        ECEFNoDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFNoDecidioFinal = [NaN, NaN, NaN];

    % Sólo se ha encontrado un punto del Sat1:
    elseif conteoPunto1Sat1 > 0

        ECEFDecididoFinal = ECEFPosible1Sat1;
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Regresar a ECEF
        distanciaDecididaFinal = norm([ECEFDecididoFinal(1) - emisorECEF(1), ECEFDecididoFinal(2) - emisorECEF(2), ECEFDecididoFinal(3) - emisorECEF(3)]);
        g1 = abs(f1Sat1(end));
        g2 = NaN;
        ECEFDecididoFinalOriginal = ECEFPosible1Sat1;
        ECEFNoDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFNoDecidioFinal = [NaN, NaN, NaN];

    % No se ha encontrado ningún punto
    else

        % No se ha encontrado ningún punto, por lo que se guarda como NaN
        % para que al graficar con errores aparezca como un valor vacío.
        
        g1 = NaN;
        g2 = NaN;
        ECEFDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFNoDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFDecididoFinal = [NaN, NaN, NaN];
        ECEFNoDecidioFinal = [NaN, NaN, NaN];
        distanciaDecididaFinal = NaN;

    end

end