%==========================================================================
%
% Función animacion_Orbitas:
%
% Función que sirve para representar la animación de las órbitas de los 
% satélites del escenario al presionar un botón.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - numeroSatelitesLeo
%   - tablaSatTPV
%   - imagenTierra
%   - constante
%   - emisorECEF
%   - nombresSatelites
%
%==========================================================================

function animacion_Orbitas(numeroSatelitesLeo, tablaSatTPV, imagenTierra, constante, emisorECEF, nombresSatelites)

    % Creación de la uifigure:
    fig = uifigure("Name", "Órbitas de los satélites", 'HandleVisibility', 'on');
    
    % Se configura el lay out de la figura:
    g = uigridlayout(fig,[2 3]);
    g.RowHeight = {'1x','fit'};
    g.ColumnWidth = {'1x','fit','1x'};
    
    % Se configuran los axes:
    axes = uiaxes(g);
    axes.Layout.Row = 1;
    axes.Layout.Column = [1 3];

    % Se etiquetan los ejes:
    xlabel(axes,'X');
    ylabel(axes, 'Y');
    zlabel(axes, 'Z');

    grid(axes, 'on');
    hold(axes, 'on');
    
    % Para cada satélite, se inicializa sin nada dibujado:
    for numeroSatelite = 1:numeroSatelitesLeo
        h(numeroSatelite) = plot3(axes, nan, nan, nan,'LineWidth', 2); % Se empieza sin nada dibujado
    end
    
    % Se crea la Tierra:
    opts1.Animacion = axes;
    opts1.Rotation = 45;
    planet3D(imagenTierra, constante, opts1);
    
    % Se crea el punto de ubicación del emisor:
    plot3(axes, emisorECEF(1),emisorECEF(2),emisorECEF(3), 'pentagram', LineWidth=1, MarkerSize=10, MarkerEdgeColor="black", MarkerFaceColor="green");
    
    % Cuando se pulsa el botón, se crean las órbitas:
    boton = uibutton(g, "Text","Dibujar Órbitas","ButtonPushedFcn", @(src,event) boton_Dibujar_Pulsado(h, tablaSatTPV, numeroSatelitesLeo));
    boton.Layout.Row = 2;
    boton.Layout.Column = 2;
    boton.BackgroundColor = "#e0e0e0";

    % Leyenda:
    legend(axes, [nombresSatelites,'', 'Emisor']);
    
    hold(axes, 'off');
    pause(0.1);

end

function boton_Dibujar_Pulsado(h, tablaSatTPV, numeroSatelitesLeo)

    % Representación en UIAxes:
    for numeroSatelite = 1:numeroSatelitesLeo
        h(numeroSatelite).XData = nan;
        h(numeroSatelite).YData = nan;
        h(numeroSatelite).ZData = nan;
        
    end
    pause(0.1);
    for k = 1:50:length(tablaSatTPV{1, 1}{1}.Posiciones(:,1))
        for numeroSatelite = 1:numeroSatelitesLeo
            % Sólo se dibuja hasta el punto k:
            h(numeroSatelite).XData = tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1:k,1);
            h(numeroSatelite).YData = tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1:k,2);
            h(numeroSatelite).ZData = tablaSatTPV{1, numeroSatelite}{1}.Posiciones(1:k,3);
            
        end
        drawnow;
    end
    
end