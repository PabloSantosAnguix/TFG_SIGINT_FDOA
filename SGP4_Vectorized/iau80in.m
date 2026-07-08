%==========================================================================
%
% Función iau80in:
%
% Esta función inicializa las matrices de nutación necesarias para los
% cálculos de reducción. La rutina necesita como entrada el nombre 
% de archivo de los ficheros.
%
% Autor:                 David Vallado           719-573-2600  27 may 2002
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                    Rango / Unidades
%   iar80       - Enteros para FK5 1980
%   rar80       - Reales para FK5 1980           Rad
%
%  Locales
%    convrt      - Factor de conversión a grados
%    i,j         - Índices
%
% [iar80,rar80] = iau80in();
%
%==========================================================================

function [iar80,rar80] = iau80in(nut80)

    % Implementación:
    % 0.0001" a radianes:
    convrt= 0.0001 * pi / (180*3600.0);
    
    % Cargar nut80.dat:
    iar80 = nut80(:,1:5);
    rar80 = nut80(:,6:9);
    
    for i=1:106
       for j=1:4
           rar80(i,j)= rar80(i,j) * convrt;
       end
    end

end