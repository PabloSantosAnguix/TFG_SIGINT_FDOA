%==========================================================================
%
% Función orbitas_Satelites:
%
% Función que sirve para representar las órbitas de los satélites del
% escenario, así como su punto de comienzo y fin.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - imagenViaLactea
%   - imagenTierra
%   - numeroSatelitesLeo
%   - tablaSatTPV
%   - constante
%   - emisorECEF
%   - nombresSatelites
%
%==========================================================================

function  orbitas_Satelites(imagenViaLactea, imagenTierra, numeroSatelitesLeo, tablaSatTPV, constante, emisorECEF, nombresSatelites)

    % Inicialización de órbitas:
    posicionesSatIniciales = strings(1, numeroSatelitesLeo);
    posicionesSatFinales = strings(1, numeroSatelitesLeo);
    drawnow;

    % Creación de la figura:
    figure('Name','Órbitas Satélites');
    background('Via Lactea', imagenViaLactea);
    hold on;
    planet3D(imagenTierra, constante);

    % Creación del punto de emisor:
    plot3(emisorECEF(1),emisorECEF(2),emisorECEF(3), 'pentagram', LineWidth=1, MarkerSize=10, MarkerEdgeColor="black", MarkerFaceColor="green");
    
    % Iteración de todos los satélites:
    for numeroSatelite = 1:numeroSatelitesLeo

        % Se representa el punto inicial:
        graficaAux = plot3(tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1,1), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1,2), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1,3),'o', 'LineWidth',1.5);

        % Se guarda el string para el legend:
        posicionesSatIniciales(numeroSatelite) = 'Posición 1 Satélite ' + string(numeroSatelite);

        % Se obtiene el color:
        graficaAux.MarkerFaceColor = graficaAux.Color;

        % Se dibujan todos los puntos menos primero y último:
        plot3(tablaSatTPV{1, numeroSatelite}{1}.Posiciones(2:end-1,1), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(2:end-1,2), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(2:end-1,3), ...
                    'LineWidth',2, 'Color', graficaAux.Color);
        
        % se representa el último punto:
        graficaAux2 = plot3(tablaSatTPV{1, numeroSatelite}{1}.Posiciones(end,1), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(end,2), ...
                    tablaSatTPV{1, numeroSatelite}{1}.Posiciones(end,3), ...
                    'square', 'LineWidth',1.5, 'Color', graficaAux.Color);
        posicionesSatFinales(numeroSatelite) = 'Posición Final Satélite ' + string(numeroSatelite);
        graficaAux2.MarkerFaceColor = graficaAux.Color;
    end

    title("Órbitas de los satélites:", 'color','black');
    legend(['', 'Emisor', reshape([posicionesSatIniciales; nombresSatelites; posicionesSatFinales], 1, [])]);
    hold off;

end