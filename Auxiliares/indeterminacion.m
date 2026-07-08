%==========================================================================
%
% Función indeterminacion:
%
% Función que resuelve la indeterminación entre el 
% punto real y espejo utilizando un satélite.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - completo
%   - ECEFPosible1
%   - ECEFPosible2
%   - emisorECEF 
%   - f1
%   - f2
%   - constante
%   - conteoPunto1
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
         indeterminacion(completo, ECEFPosible1, ECEFPosible2, emisorECEF, f1, f2, constante, conteoPunto1)

    % Inicialización de variables:
    equivocacion = false;
    
    % Se encuentran los dos puntos:
    if completo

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
        
        % Finalmente se establece el punto decidido sobre tierra si es que no lo
        % está ya (con errores en pos y vel del sat en orbita puede dar por
        % encima o por debajo), porque es conocido que debe estar sobre la superficie
        % terrestre, reduciendo así el error.
    
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Se regresa a ECEF
    
        % Cálculo de distancia final elegido-emisor:
        distanciaDecididaFinal = norm(ECEFDecididoFinal - emisorECEF);
        
        % Se proyecta el punto no decidido como ayuda para determinar si ha
        % habido equivocación a la hora de elegir entre Real-Espejo:
        auxiliarECEFNoDecididoFinal = eceftolatlonalt(ECEFNoDecidioFinal, constante);           % [lat lon alt]
        auxiliarECEFNoDecididoFinal(3) = 0;                                                     % Forzar la altura a 0 m
        auxiliarECEFNoDecididoFinal = latlonalttoecef(auxiliarECEFNoDecididoFinal, constante);  % Se regresa a ECEF

        % Si distancia real emisor - emisor decidido > distancia espejo decidido - real emisor: Equivocación.
        if norm(ECEFDecididoFinal - emisorECEF) > norm(auxiliarECEFNoDecididoFinal - emisorECEF)
            % Equivocación al clasificar:
            equivocacion = true;
        else
            % Acierto al clasificar:
            equivocacion = false;
        end

    % Se encuentra un solo punto:
    elseif conteoPunto1 > 0

        % No se ha encontrado el punto 2 pero sí el 1, así que se elige ese antes de no elegir ninguno:
        % Guardamos distancias entre los dos puntos y emisor:
        distanciaFinal1 = norm(ECEFPosible1 - emisorECEF);
        distanciaFinal2 = NaN;
        ECEFDecididoFinal = ECEFPosible1;
        lla = eceftolatlonalt(ECEFDecididoFinal, constante);  % [lat lon alt]
        lla(3) = 0;                                           % Forzar la altura a 0 m
        ECEFDecididoFinal = latlonalttoecef(lla, constante);  % Se regresa a ECEF
        distanciaDecididaFinal = norm(ECEFDecididoFinal - emisorECEF);
        g1 = abs(f1(end));
        g2 = NaN;
        ECEFDecididoFinalOriginal = ECEFPosible1;
        ECEFNoDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFNoDecidioFinal = [NaN, NaN, NaN];

    % No se ha encontrado ningún punto:
    else

        % No se ha encontrado ningún punto, por lo que se guarda como NaN
        % para que al graficar con errores aparezca como un valor vacío.
        distanciaFinal1 = NaN;
        distanciaFinal2 = NaN;
        g1 = NaN;
        g2 = NaN;
        ECEFDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFNoDecididoFinalOriginal = [NaN, NaN, NaN];
        ECEFDecididoFinal = [NaN, NaN, NaN];
        ECEFNoDecidioFinal = [NaN, NaN, NaN];
        distanciaDecididaFinal = NaN;

    end
    
end