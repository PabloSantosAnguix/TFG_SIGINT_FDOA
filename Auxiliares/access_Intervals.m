%==========================================================================
%
% Función access_Intervals:
%
% Función que calcula los intervalos de tiempo en los que existe una visual 
% entre satélite y emisor.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - tablaSatTPV
%   - emisorECEF
%   - numeroSatelite
% ------
% OUTPUTS:
% ------
%   - intervalos
%
%==========================================================================

function intervalos = access_Intervals(tablaSatTPV, emisorECEF, numeroSatelite)

    % Inicialización de valores:
    intervalNumber = 0;
    visual = false;
    % https://es.mathworks.com/matlabcentral/answers/244084-is-there-a-simpler-way-to-create-an-empty-table-with-a-list-of-variablenames
    campos = {'IntervalNumber', 'StartTime', 'EndTime', 'Duration'};
    tablaCreada = false;
    existeIntervalo = false;

    % Se recorre toda la tabla de posiciones del satélite:
    for i = 1:height(tablaSatTPV{1, numeroSatelite})

        % Creación del vector que conecta emisor a satélite:
        vectorASatelite = tablaSatTPV{1, numeroSatelite}.Posiciones(i,:) - emisorECEF;

        % Cálculo del ángulo entre vector de posicion ECEF del emisor y 
        % vector que conecta emisor a satélite:
        theta = acosd((dot(emisorECEF, vectorASatelite)/(norm(emisorECEF)*norm(vectorASatelite))));

        if theta < 90 && not(visual)
            % Se entra en la visual del emisor:
            existeIntervalo = true;
            visual = true;
            % Se empiezan a tomar muestras:
            StartTime = tablaSatTPV{1, numeroSatelite}.Time(i,:);

        elseif theta >= 90 && (visual)
            % Se sale de la visual del emisor:
            visual = false;
            % Finalización de toma de muestras y se cuenta la duración:
            EndTime = tablaSatTPV{1, numeroSatelite}.Time(i-1,:);
            Duration = seconds(EndTime - StartTime);
            intervalNumber = intervalNumber + 1;

            % Si no se ha creado la tabla se hace, si se ha creado porque
            % ya hay intervalos se concatenan:
            if not(tablaCreada)
                intervalos = table(intervalNumber, StartTime, EndTime, Duration, 'VariableNames', campos);
                tablaCreada = true;
            else
                intervalosAux = table(intervalNumber, StartTime, EndTime, Duration, 'VariableNames', campos);
                intervalos = [intervalos; intervalosAux];
            end

        elseif i == height(tablaSatTPV{1, numeroSatelite}) && visual
            % Se llega al final de las muestras pero 
            % no se ha  salido de la visual:
            EndTime = tablaSatTPV{1, numeroSatelite}.Time(i,:);
            Duration = seconds(EndTime - StartTime);
            intervalNumber = intervalNumber + 1;

            % Si no se ha creado la tabla se hace, si se ha creado porque
            % ya hay intervalos se concatenan:
            if not(tablaCreada)
                intervalos = table(intervalNumber, StartTime, EndTime, Duration, 'VariableNames', campos);
                tablaCreada = true;
            else
                intervalosAux = table(intervalNumber, StartTime, EndTime, Duration, 'VariableNames', campos);
                intervalos = [intervalos; intervalosAux];
            end
        
        end
    end

    % Si no hay un intervalo para un satélite, se devuelve un NaN como control:
    if not(existeIntervalo)
        intervalos = NaN;
    end
    
end