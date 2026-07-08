%==========================================================================
%
% Función grids:
%
% Función que sirve para representar los grids completos y 
% finales en 2D y 3D.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - LLAGrid
%   - LLAFinalGrid
%   - emisorLLA
%   - LLAPosicionOrbita1
%   - imagenViaLactea
%   - imagenTierra
%   - constante
%   - ECEFFinalGrid
%   - espaciado
%
%==========================================================================

function grids(LLAGrid, LLAFinalGrid, emisorLLA, LLAPosicionOrbita1, imagenViaLactea, imagenTierra, constante, ECEFFinalGrid, espaciado)
    
    %% Figuras para Grid completo:
    % 2D:
    drawnow;
    figure('Name','Grid completo 2D');
    geoplot(LLAGrid(:,1), LLAGrid(:,2), "+", LineWidth=1, MarkerSize=6, MarkerEdgeColor="red");
    hold on;
    geoplot(LLAGrid(:,1), LLAGrid(:,2), "o", LineWidth=1, MarkerSize=6, MarkerEdgeColor="red");
    title("Grid completo 2D para un espaciado de " + espaciado + " grados.");
    geobasemap satellite;
    hold off;
    
    % 3D:
    drawnow;
    figure('Name','Grid completo 3D');
    background('Via Lactea', imagenViaLactea);
    hold on;
    planet3D(imagenTierra, constante);
    aux = latlonalttoecef([LLAGrid(:,1), LLAGrid(:,2), zeros(length(LLAGrid(:,1)))], constante);

    % Radio de cada punto-esfera:
    r = 100000;
    
    % Malla de punto-esfera:
    [xs, ys, zs] = sphere(50);
    
    for k = 1:size(LLAGrid,1)
    
        x0 = aux(k,1);
        y0 = aux(k,2);
        z0 = aux(k,3);
    
        puntosEsferaGrid1(k) = surf(r*xs + x0, r*ys + y0, r*zs + z0, ...
                               'FaceColor','red', 'EdgeColor','none');
    end

    % Se pone luz y cambia de cámara al escenario:
    aux2 = latlonalttoecef(LLAPosicionOrbita1(1,:), constante);
    light('Position',[aux2(1),aux2(2),aux2(3)]);
    view(aux2);
    title("Grid completo 3D para un espaciado de " + espaciado + " grados.");
    hold off;

    %% Figuras para Grid final:
    % 2D:
    drawnow;
    figure('Name','Grid final 2D');
    geoplot(LLAFinalGrid(:,1), LLAFinalGrid(:,2), "+", LineWidth=1, MarkerSize=16, MarkerEdgeColor="red");
    hold on;
    geoplot(LLAFinalGrid(:,1), LLAFinalGrid(:,2), "o", LineWidth=1, MarkerSize=16, MarkerEdgeColor="red");
    geoplot(emisorLLA(1), emisorLLA(2), "--pentagram", LineWidth=1, MarkerSize=16, MarkerEdgeColor="black", MarkerFaceColor="green");
    text(emisorLLA(1), emisorLLA(2), "Emisor", "HorizontalAlignment", "center", "VerticalAlignment", "bottom", "FontWeight", "bold");
    geoplot(LLAPosicionOrbita1(1), LLAPosicionOrbita1(2), "--^", LineWidth=1.5, MarkerSize=8, MarkerEdgeColor="b");
    text(LLAPosicionOrbita1(1), LLAPosicionOrbita1(2), "LLA Posición Órbita 1", "HorizontalAlignment", "center", "VerticalAlignment", "bottom", "FontWeight", "bold");
    title("Grid final 2D para un espaciado de " + espaciado + " grados.");
    geobasemap satellite;
    hold off;

    % 3D:
    drawnow;
    figure('Name','Grid final 3D');
    background('Via Lactea', imagenViaLactea);
    hold on;
    planet3D(imagenTierra, constante);

    % Radio de cada punto-esfera:
    r = 100000;
    
    % Malla de punto-esfera:
    [xs, ys, zs] = sphere(50);
    
    for k = 1:size(ECEFFinalGrid,1)
    
        x0 = ECEFFinalGrid(k,1);
        y0 = ECEFFinalGrid(k,2);
        z0 = ECEFFinalGrid(k,3);
    
        puntosEsferaGrid2(k) = surf(r*xs + x0, r*ys + y0, r*zs + z0, ...
                               'FaceColor','red', 'EdgeColor','none');
    
    end

    % Se pone luz y cambia de cámara al escenario:
    aux2 = latlonalttoecef(LLAPosicionOrbita1(1,:), constante);
    light('Position',[aux2(1),aux2(2),aux2(3)]);
    view(aux2);
    title("Grid final 3D para un espaciado de " + espaciado + " grados.");
    hold off;

end