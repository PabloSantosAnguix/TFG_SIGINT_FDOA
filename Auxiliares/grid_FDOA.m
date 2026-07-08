%==========================================================================
%
% Función grid_FDOA:
%
% Función que itera sobre todos los puntos del Grid hasta que por Taylor
% se encuentran los dos posibles puntos o se acaban los puntos del Grid 
% sobre los que iterar.
% Si no encuentra ambos puntos, reduce el espaciado del Grid si es posible
% y vuelve a buscar. 
% Si no puede reducir el espaciado del Grid, acaba el
% programa, haya encontrado los dos puntos o no.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - sateliteDecidido
%   - modoResultado
%   - errores
%   - errorFrecuencia
%   - espaciadoMaximo
%   - espaciadoMinimo
%   - muestras
%   - frecuenciaCentral
%   - constante
%   - emisorLLA
%   - emisorECEF
%   - tablaSatATPVD
%   - imagenTierra
%   - imagenViaLactea
% ------
% OUTPUTS:
% ------
%   - completo
%   - ECEFPosible1
%   - ECEFPosible2
%   - f1
%   - f2
%   - conteoPunto1
%
%==========================================================================

function [completo, ECEFPosible1, ECEFPosible2, f1, f2, conteoPunto1] = grid_FDOA(sateliteDecidido, modoResultado, errores, errorFrecuencia, espaciadoMaximo, espaciadoMinimo, muestras, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea)
    
    % Se establece un número de iteraciones máximas, para que no entre en un bucle infinito si diverge:
    iteracionesMaximas = 200;

    if modoResultado == 2
        vectorErrorPosiciones =  (errores(1,1)) + (errores(1,2)-errores(1,1)) .* rand(size(muestras,1),3);
        vectorErrorVelocidades = (errores(1,1)) + (errores(1,2)-errores(1,1)) .* rand(size(muestras,1),3);
        muestras.Posiciones = muestras.Posiciones + vectorErrorPosiciones;
        muestras.Velocidades = muestras.Velocidades + vectorErrorVelocidades;
    elseif modoResultado == 3
        vectorErrorFrecuencia = (-errorFrecuencia + (errorFrecuencia - -errorFrecuencia)) .* rand(size(muestras,1),1);
        muestras.DesplazamientoDoppler = muestras.DesplazamientoDoppler + vectorErrorFrecuencia;
    end
    
    completo = false;
    ECEFPosible1 = [0 0 0]; ECEFPosible2 = [0 0 0];
    puntoGrid = 1;
    conteoPunto1 = 0;

    if modoResultado == 1
        latGeoplot = 0;
        lonGeoplot = 0;
        n = strings(1);
    end
    f1 = 0;
    f2 = 0;
    N = size(muestras,1); % El número de muestras que se obtienen
    PosicionesMuestras = muestras.Posiciones;
    VelocidadesMuestras = muestras.Velocidades;
    DesplazamientoDopplerMuestras = muestras.DesplazamientoDoppler;

    % Iteración sobre todas las posiciones del Grid:
    while puntoGrid
    
        if puntoGrid == 1
            % Como primer paso, obtención del Grid:
            [LLAFinalGrid, ECEFFinalGrid] = gridLLA(modoResultado, espaciadoMaximo, muestras, emisorLLA, constante, imagenTierra, imagenViaLactea);
        end
        
        % Inicialización de "u", el primer punto supuesto:
        u = ECEFFinalGrid(puntoGrid,:);
        if modoResultado == 1
            fprintf("----------------------------------------\n");
            fprintf("Punto del Grid %d)\nU inicial:                %d %d %d\nPosición real del emisor: %d %d %d\n", puntoGrid, u(1:3), emisorECEF(1:3));
        end

        % Creación de latGeoplot y lonGeoplot junto a "n" (Sus Strings) para dibujar después:
        LLAInicial = LLAFinalGrid(puntoGrid,:);
        latGeoplot(1) = LLAInicial(1);
        lonGeoplot(1) = LLAInicial(2);
        n(1) = "Punto Estimado Inicial 0";
        
        % Inicialización de variables auxialiares:
        uAux1 = [0 0 0]; uAux2 = [0 0 0]; uAux3 = [0 0 0];
        % deltaAux1 = [0 0 0]; deltaAux2 = [0 0 0]; deltaAux3 = [0 0 0];
    
        epsilon = 1; % "Epsilon depends on the required localization accuracy (m)."
    
        % Iteración sobre el máximo de iteraciones posibles de la serie de Taylor:
        for numeroIteracion = 1:iteracionesMaximas
            encontradoUnPunto = false;
            % Llamada a la función "algoritmo_Taylor" para obtener f y FPrima:
            [f, FPrima] = algoritmo_Taylor(u, constante.SemiejeMayor, constante.SemiejeMenor, frecuenciaCentral, constante, N, PosicionesMuestras, VelocidadesMuestras, DesplazamientoDopplerMuestras);
            delta = - (FPrima \ f)';  % 3x1, Δu = -f(u0)/F'(u0), se utiliza \ dado que son matrices.
            deltaNorm = norm(delta);
            
            if (numeroIteracion>3) && (deltaNorm < 200000 || ((norm(uAux3 - uAux2) <=50 && norm(uAux2 - uAux1) <=50)))
                % Si se cumplen las condiciones del if, se está cerca de uno de
                % los dos puntos. Ya no hay que limitar el algoritmo a
                % actualizar en base a una distancia máxima. Tampoco se fuerza a
                % actualizar en "tierra", a altura 0, dado que el punto
                % "espejo" del real, por la rotación de la Tierra nos puede dar
                % o por "encima" o por " debajo" de la superficie terrestre,
                % depende del tiempo de sampleo y número de muestras. Ésto será
                % clave para tratar de decantarnos por un punto u otro en
                % adelante.
    
                % Se actualiza la suposición inicial:
                lambda = 1; % Se utiliza λ como un amortiguamiento de Δu.
                u = u + lambda*delta;
                
                if modoResultado == 1
                    % Se añade esto solo para el geoplot:
                    lla = eceftolatlonalt(u, constante);    % [lat lon alt]
                    lla(3) = 0;                             % Forzar la altura a 0 m
                end
                % fprintf("Proximidades de uno de los 2 puntos posibles.\n")
                % fprintf("Lambda: %d\n", lambda)
                % fprintf("Delta norm: %d\n", deltaNorm)
            else
                % Se reduce la distancia máxima de actualización, para que no
                % pegue pasos enormes y se vuelva inestable:
                % la norma de lambda*delta tomará siempre 200000:
                lambda = 200000/deltaNorm; % Se utiliza λ como un amortiguamiento de Δu.

                % Se actualiza la suposición inicial:
                u = u + lambda*delta;
    
                % Se proyecta exactamente sobre la superficie WGS84
                % Se hace ésto para que las actualizaciones de posición "u" por
                % el algoritmo de Taylor siempre queden en "tierra", a altura 0.
    
                lla = eceftolatlonalt(u, constante);    % [lat lon alt]
                lla(3) = 0;                             % Forzar la altura a 0 m
                u = latlonalttoecef(lla, constante);    % Regresar a ECEF
            end
            
            if modoResultado == 1
                % Se actualiza latGeoplot y lonGeoplot junto a "n" (Sus Strings) para dibujar después:
                latGeoplot(numeroIteracion+1) = lla(1);
                lonGeoplot(numeroIteracion+1) = lla(2);
                n(numeroIteracion+1) = "E" + numeroIteracion;
            end

            if norm(delta) < epsilon
                % Se ha alcanzado la precisión requerida en la localización, por lo que detiene de iterar.
                if isequal(ECEFPosible1, [0 0 0])
                    % Se encuntra el punto 1 posible.
                    ECEFPosible1 = u;
                    LLAPosible1 = eceftolatlonalt(ECEFPosible1, constante);
                    f1 = f;
                    if modoResultado == 1
                        fprintf("U final:                  %d %d %d\n", ECEFPosible1(1:3));
                        fprintf("Se ha encontrado el punto posible 1 de interés.\n");
                        LLAFinal = LLAPosible1;
                        actualizaciones_u(tablaSatATPVD, constante, latGeoplot, lonGeoplot, LLAFinal, emisorLLA, puntoGrid, numeroIteracion, n, sateliteDecidido, espaciadoMaximo);
                        encontradoUnPunto = true;
                    end

                elseif isequal(ECEFPosible2, [0 0 0]) && (norm(ECEFPosible1 - u) > 100*epsilon)
                    % Se encuntra el punto 2 posible.
                    % Con la segunda condición del elseif únicamente se garantiza
                    % que no se haya vuelto a detectar el punto 1
                    ECEFPosible2 = u;
                    LLAPosible2 = eceftolatlonalt(ECEFPosible2, constante);
                    f2 = f;
                    if modoResultado == 1
                        fprintf("U final:                  %d %d %d\n", ECEFPosible2(1:3));
                        fprintf("Se ha encontrado el punto posible 2 de interés.\n");
                        fprintf("----------------------------------------\n");
                        LLAFinal = LLAPosible2;
                        actualizaciones_u(tablaSatATPVD, constante, latGeoplot, lonGeoplot, LLAFinal, emisorLLA, puntoGrid, numeroIteracion, n, sateliteDecidido, espaciadoMaximo);
                        encontradoUnPunto = true;
                    end
                    % Se pone "completo" a "true" para salir de los bucles en adelante:
                    completo = true;
                else
                    % Se vuelve a encontrar el punto 1:
                    if modoResultado == 1
                        fprintf("Se ha vuelto a encontrar el punto posible 1 de interés.\n");
                        LLAFinal = LLAPosible1;
                    end
                    % Guardar el conteo del punto 1:
                    conteoPunto1 = conteoPunto1 + 1;
                end
                break;
            end
            
            % Se actualizan las uAuxX con el tiempo:
            if numeroIteracion ==1
                uAux1 = u; 
            elseif numeroIteracion==2
                uAux2 = u; 
            elseif numeroIteracion==3
                uAux3 = u; 
            else
                uAux1 = uAux2; uAux2 = uAux3; uAux3 = u; 
            end
            
            if numeroIteracion == iteracionesMaximas
                if modoResultado == 1 
                    fprintf("Para el punto del Grid %d no se ha encontrado la ubicación.\n", puntoGrid);
                    LLAFinal = lla;
                end
                
            end
        end

        if modoResultado == 1 && ~encontradoUnPunto
            limiteFiguras = 5;
            if puntoGrid <= limiteFiguras
                % Control de que no se pinten demasiadas figuras si no
                % converge, podría hacer demasiadas y que MATLAB falle.
                % Representación del recorrido de las actualizaciones de "u":
                actualizaciones_u(tablaSatATPVD, constante, latGeoplot, lonGeoplot, LLAFinal, emisorLLA, puntoGrid, numeroIteracion, n, sateliteDecidido, espaciadoMaximo)
            elseif puntoGrid == 21
                fprintf("Info: Se ha superado el límite de creación de figuras (%d) para los distintos puntos del Grid.\n", limiteFiguras);
            end
        end
        if completo
            % Se han encontrado los dos posibles puntos, por lo que se para de
            % iterar en el Grid:
            break;
        end
    
        puntoGrid = puntoGrid + 1;
    
        if puntoGrid == length(ECEFFinalGrid)
            
            % fprintf("Reducción del espaciado en Latitud y Longitud.\n");
            
            % Si para el espaciado del Grid no se han encontrado los 2
            % puntos, se reduce el espaciado en Latitud y Longitud y se vuelve a intentar. 
            % En resumen, se hace el Grid más denso para intentar obtener todos los puntos.
    
            if espaciadoMaximo == espaciadoMinimo
                % No se ha encontrado alguno de los dos puntos, o niguno, se detiene la ejecución.
                % fprintf("Se ha llegado al espaciado mínimo en el Grid, por lo que se deja de buscar.\n");
                break;
            else
                % Reseteo del puntoGrid para volver a empezar con otro Grid y se reduce el espaciado:
                puntoGrid = 1; 
                espaciadoMaximo = espaciadoMaximo - 5;
            end
        end
        
        if modoResultado == 1
            % Reseteo de latGeoplot y lonGeoplot junto a "n" (Sus Strings):
            latGeoplot = 0;
            lonGeoplot = 0;
            n = "";
        end
    end

end