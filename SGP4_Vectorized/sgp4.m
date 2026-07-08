%==========================================================================
%
% Función sgp4:
%
% La función sgp4 implementa el modelo SGP4, utilizado para propagar
% órbitas de satélites a partir de elementos TLE (Two-Line Elements).
% Con esta función se busca, paso a paso:
% 1. Leer los parámetros orbitales del TLE.
% 2. Aplicar perturbaciones gravitatorias y atmosféricas.
% 3. Resolver la posición orbital futura.
% 4. Obtener vectores posición y velocidad en coordenadas espaciales.
%--------------------------------------------------------------------------
% Creado por:            Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - tsince: Tiempo transcurrido desde la época del TLE (en minutos)
%   - tlsStruct: Estructura con los parámetros orbitales del TLE.
%
% ------
% OUTPUTS:
% ------
%   - position: posición/es del satélite
%   - velocity: Velocidad/es del satélite
%
%==========================================================================

function [position, velocity] = sgp4(tsince, tleStruct)

    ae = 1.0;
    tothrd = (2.0/3.0);
    XJ3 = -2.53881e-6;
    e6a = 1.0E-6;
    xkmper = 6378.137; % Radio de la Tierra [km]; WGS-84
    ge = 398600.8;     % Constante gravitacional de la Tierra [km^3/s^2]
    CK2 = (1.0826158e-3 / 2.0);
    CK4 = (-3.0 * -1.65597e-6 / 8.0);
    
    % Constantes
    s = ae + 78 / xkmper;
    qo = ae + 120 / xkmper;
    xke = sqrt((3600.0 * ge) / (xkmper^3));
    qoms2t = ((qo - s)^2)^2;

    % Cálculo de los parámetros orbitales iniciales corregidos:
    temp2 = xke / (tleStruct.MeanMotion);
    a1 = temp2^tothrd;
    cosio = cos (tleStruct.Inclination);
    theta2 = (cosio^2);
    x3thm1 = 3.0 * theta2 - 1.0;
    eosq = (tleStruct.Eccentricity^2);
    betao2 = 1.0 - eosq;
    betao = sqrt(betao2);
    del1 = 1.5 * CK2 * x3thm1 / ((a1^2) * betao * betao2);
    ao = a1 * ( 1.0 - del1*((1.0/3.0) + del1 * (1.0 + (134.0/81.0) * del1)));
    delo = 1.5 * CK2 * x3thm1 / ((ao^2) * betao * betao2);
    xnodp = (tleStruct.MeanMotion)/(1.0 + delo);
    aodp = ao/(1.0 - delo);

    % Inicialización
    % Para perigeos menores de 220 kilómetros, se activa la 'flag' isimp y
    % las ecuaciones se truncan a una variación lineal en sqrt(a) y
    % una variación cuadrática en la anomalía media.
    % Además, se eliminan el término c3, el término delta omega y el término delta m.

    isimp = 0;
    % Comprobación del perigeo, si satélite <220 km, se usa una versión
    % simplificada del modelo, dado que el arrastre atmosférico domina y
    % algunos términos perturbativos dejan de ser válidos:
    if ((aodp * (1.0 - tleStruct.Eccentricity)/ ae) < (220.0/xkmper + ae))
        isimp = 1;
    end
    % Para perigeos por debajo de 156 km, se modifican los valores de s y qoms2t.
    s4 = s;
    qoms24 = qoms2t;
    perige = (aodp * (1.0 - tleStruct.Eccentricity) - ae) * xkmper;
    if (perige < 156)
        s4 = perige - 78.0;
        if (perige <= 98)
            s4 = 20.0;
        end
        qoms24 = (((120.0 - s4) * ae / xkmper)^4.0);
        s4 = s4 / xkmper + ae;
    end
    pinvsq = 1.0 / ( (aodp^2) * (betao2^2) );
    tsi = 1.0 / (aodp - s4);
    eta = aodp * (tleStruct.Eccentricity) * tsi;
    etasq = (eta^2);
    eeta = (tleStruct.Eccentricity) * eta;
    psisq = abs( 1.0 - etasq);
    coef = qoms24 * (tsi^4.0);
    coef1 = coef / (psisq^3.5);

    % Cálculo de coeficientes de perturbación (perturbaciones
    % gravitacionales, arrastre atmosférico, variaciones orbitales
    % seculares y periódicas:
    c2 = coef1 * xnodp * (aodp * (1.0 + 1.5 * etasq + eeta * (4.0 + etasq)) + 0.75 * CK2 * tsi / psisq * x3thm1 * (8.0 + 3.0 * etasq * (8.0 + etasq)));
    c1 = (tleStruct.BStar) * c2;
    sinio = sin(tleStruct.Inclination);
    a3ovk2 = -XJ3 / CK2 * (ae^3.0);
    c3 = coef * tsi * a3ovk2 * xnodp * ae * sinio / (tleStruct.Eccentricity);
    x1mth2 = 1.0 - theta2;
    c4 = 2.0 * xnodp * coef1 * aodp * betao2 * ( eta * (2.0 + 0.5 * etasq) + (tleStruct.Eccentricity) * (0.5 + 2.0 * etasq) - 2.0 * CK2 * tsi / (aodp * psisq) * ( -3.0 * x3thm1 * ( 1.0 - 2.0 * eeta + etasq * (1.5 - 0.5*eeta)) + 0.75 * x1mth2 * (2.0 * etasq - eeta * (1.0 + etasq)) * cos(2.0 * (tleStruct.ArgumentOfPeriapsis))));
    c5 = 2.0 * coef1 * aodp * betao2 * (1.0 + 2.75 * (etasq + eeta) + eeta * etasq);
    theta4 = (theta2^2);
    temp1 = 3.0 * CK2 * pinvsq * xnodp;
    temp2 = temp1 * CK2 * pinvsq;
    temp3 = 1.25 * CK4 * pinvsq * pinvsq * xnodp;

    % Velocidades angulares seculares: xmdot, omgdot y xnodot, se utilizan 
    % para calcular cómo evolucionan con el tiempo anomalía media, argmento
    % del perigeo, RAAN: representa la precesión orbital:
    xmdot = xnodp + 0.5 * temp1 * betao * x3thm1 + 0.0625 * temp2 * betao * (13.0 - 78.0 * theta2 + 137.0 * theta4);
    x1m5th = 1.0 - 5.0 * theta2;
    omgdot = -0.5 * temp1 * x1m5th + 0.0625 * temp2 * (7.0 - 114.0 * theta2 + 395.0 * theta4) + temp3 * (3.0 - 36.0 * theta2 + 49.0 * theta4);
    xhdot1 = -temp1 * cosio;
    xnodot = xhdot1 + (0.5 * temp2 * (4.0 - 19.0 * theta2) + 2.0 * temp3 * (3.0 - 7.0 * theta2)) * cosio;
    omgcof = (tleStruct.BStar) * c3 * cos(tleStruct.ArgumentOfPeriapsis);
    xmcof = -(2.0/3.0) * coef * (tleStruct.BStar) * ae / eeta;
    xnodcf = 3.5 * betao2 * xhdot1 * c1;
    t2cof = 1.5 * c1;
    xlcof = 0.125 * a3ovk2 * sinio * (3.0 + 5.0 * cosio) / (1.0 + cosio);
    aycof = 0.25 * a3ovk2 * sinio;
    delmo = ((1.0 + eta * cos(tleStruct.MeanAnomaly))^3);
    sinmo = sin(tleStruct.MeanAnomaly);
    x7thm1 = 7.0 * theta2 - 1.0;
    if (isimp==0)	
        c1sq = (c1^2);
        d2 = 4.0 * aodp * tsi * c1sq;
        temp = d2 * tsi * c1 / 3.0;
        d3 = (17.0 * aodp + s4)*temp;
        d4 = 0.5 * temp * aodp * tsi * (221.0 * aodp + 31.0 * s4) * c1;
        t3cof = d2 + 2.0*c1sq;
        t4cof = 0.25 * (3.0 * d3 + c1 * (12.0 * d2 + 10.0 * c1sq));
        t5cof = 0.2 * (3.0 * d4 + 12.0 * c1 * d3 + 6.0 * d2 * d2 + 15.0 * c1sq * (2.0 * d2 + c1sq));
    end

    % Actualización por gravedad secular y arrastre atmosférico.
    % xmdf, omgadf, xnoddf propagan los elementos orbitales hasta el
    % instante tsince, es decir, actualizan la órbita al tiempo deseado:
    xmdf = tleStruct.MeanAnomaly + xmdot .* tsince;
    omgadf = tleStruct.ArgumentOfPeriapsis + omgdot .* tsince;
    xnoddf = tleStruct.RightAscensionOfAscendingNode + xnodot .* tsince;
    omega = omgadf;
    xmp = xmdf;
    tsq = (tsince.^2);
    xnode = xnoddf + xnodcf * tsq;

    % tempa, tempe y templ aplican correcciones por arrastre atmosférico:
    tempa = 1.0 - c1 .* tsince;
    tempe = (tleStruct.BStar) * c4 .* tsince;
    templ = t2cof .* tsq;
    if (isimp == 0)
        delomg = omgcof .* tsince;
        delm = xmcof*(((1.0 + eta * cos(xmdf)).^ 3.0) - delmo);
        temp = delomg + delm;
        xmp = xmdf + temp;
        omega = omgadf - temp;
        tcube = tsq .* tsince;
        tfour = tcube .*tsince;
        tempa = tempa - d2 * tsq - d3 * tcube - d4 * tfour;
        tempe = tempe + (tleStruct.BStar) * c5 * (sin(xmp) - sinmo);
        templ = templ + t3cof .* tcube + (t4cof + t5cof .*tsince) .* tfour;
    end

    % a, e y xl obtienen los elementos orbitales corregidos, semieje mayor,
    % excentricidad y longitud media: cálculo de la nueva órbita:
    a = aodp * (tempa.^2);
    e = (tleStruct.Eccentricity) - tempe;
    xl = xmp + omega + xnode + xnodp*templ;
    beta = sqrt(1.0 - (e.^2));
    xn = xke ./ (a.^1.5);

    % Perturbaciones periódicas de largo período (gravitatorias y
    % geométricas:
    axn = e .* cos(omega);
    temp = 1.0 ./ (a .* (beta.^2));
    xll = temp .* xlcof .* axn;
    aynl = temp * aycof;
    xlt = xl + xll;
    ayn = e .* sin(omega) + aynl;

    % Resolver la ecuación de Kepler
    % Resolución iterativa de la ecuación de Kepler.
    % Obtención de la posición angular real del satélite en la órbita.
    % Es uno de los núcleos matemáticos del propagador:
    capu = fmod2p(xlt - xnode);
    temp2 = capu;
    for i = 1:10
        sinepw = sin(temp2);
        cosepw = cos(temp2);
        temp3 = axn .* sinepw;
        temp4 = ayn .* cosepw;
        temp5 = axn .* cosepw;
        temp6 = ayn .* sinepw;
        epw = (capu - temp4 + temp3 - temp2) ./ (1.0 - temp5 - temp6) + temp2;
        temp2 = epw;
    end
    
    % Magnitudes/ Cantidades preliminares de corto período
    % r, rdot y u, Calculan distancia radial, velocidad radial y 
    % argumento de latitud, con esto ya puede obtenerse la posición
    % espacial:
    ecose = temp5 + temp6;
    esine = temp3 - temp4;
    elsq = (axn.^2) + (ayn.^2);
    temp = 1.0 - elsq;
    pl = a .* temp;
    r = a .* (1.0 - ecose);
    temp1 = 1.0 ./ r;
    rdot = xke * sqrt(a) .* esine .* temp1;
    rfdot = xke * sqrt(pl) .* temp1;
    temp2 = a .* temp1;
    betal = sqrt(temp);
    temp3 = 1.0 ./ (1.0 + betal);
    cosu = temp2 .* (cosepw - axn + ayn .* esine .* temp3);
    sinu = temp2 .* (sinepw - ayn - axn .* esine .* temp3);
    u = actan(sinu, cosu);
    sin2u = 2.0 .* sinu .* cosu;
    cos2u = 2.0 * (cosu.^2) - 1.0;
    temp = 1.0 ./ pl;
    temp1 = CK2 * temp;
    temp2 = temp1 .* temp;
    % Actualización por perturbaciones de corto período (J2)
    rk = r .* (1.0 - 1.5 * temp2 .* betal * x3thm1) + 0.5 * temp1 .* x1mth2 .* cos2u;
    uk = u - 0.25 * temp2 .* x7thm1 .* sin2u;
    xnodek = xnode + 1.5 * temp2 .* cosio .* sin2u;
    xinck = (tleStruct.Inclination) + 1.5 * temp2 .* cosio .* sinio .* cos2u;
    rdotk = rdot - xn .* temp1 .* x1mth2 .* sin2u;
    rfdotk = rfdot + xn .* temp1 .* (x1mth2 * cos2u + 1.5 * x3thm1);
    % Vectores de orientación
    % Construcción de los vectores unitarios del sistema orbital:
    % radial, transversal y normal orbital.
    % Sirven para transformar desde coordenadas orbitales a espaciales.
    MV.v(1,:) = -sin(xnodek) .* cos(xinck);
    MV.v(2,:) = cos(xnodek) .* cos(xinck);
    MV.v(3,:) = sin(xinck);
    
    NV.v(1,:) = cos(xnodek);
    NV.v(2,:) = sin(xnodek);
    NV.v(3,:) = 0;
    
    for i=1:3
	    UV.v(i,:) = MV.v(i,:) .* sin(uk) + NV.v(i,:) .* cos(uk);
	    VV.v(i,:) = MV.v(i,:) .* cos(uk) - NV.v(i,:) .* sin(uk);
    end
    
    % Posición + Velocidad
    % Cálculo final del vector de posición y velocidad:
    num = length(tsince);
    pos = zeros(3,num);
    vel = zeros(3,num);
    for i=1:3
	    pos(i,:) = rk .* UV.v(i,:);
	    vel(i,:) = rdotk .* UV.v(i,:) + rfdotk .* VV.v(i,:);
    end
    position = zeros(3,num);
    velocity = zeros(3,num);

    % Conversión de los vectores internos del modelo al sistema final 
    % deseado: ECEF; TEME; ECI, etc:
    for i = 1:num
        [position(:,i), velocity(:,i)] = Convert_Sat_State(pos(:,i), vel(:,i));
    end

end