%% Capstone project 

clear all
close all
clc

% Take 2025 buoy data 45007 from NOAA stationed in Lake Superior

data = readmatrix('NOAA Data 45007.xlsx','NumHeaderLines',2);

year = data(:, 1);
month = data(:, 2);
day = data(:, 3);
hour = data(:, 4);
minute = data(:, 5);

% Find Important data columns to study with
WVHT = data(:,9); % Significant Wave Height (m)
DPD = data(:,7); % Dominant Wave Period (s)
APD = data(:, 8); % Average Wave Period (s)
timeUTC = datetime(year, month, day, hour, minute,0);

WVHT(WVHT >= 99) = NaN;
DPD(DPD >= 99) = NaN;
APD(APD >= 99) = NaN;

% WVHT is Significant Wave Height or the average height measured
% from through to crest of the highest one-thrid wave recorded
% over 20 minutes

% Average out data and get rid of faulty data points
H_data = mean(WVHT,'omitnan') % Mean wave height from data
T_data = mean(APD,'omitnan') % Mean wave period
A_data = H_data/2; % Mean Amplitude
omega_data = 2*pi/T_data; % Mean angular frequency

% Mechanical Limits
r_max  = 2.36 * 0.0254; % Converts 4 inches to meters
RPM_target = 120;

% Convert RPM to frequency and Model Period
f_m = RPM_target / 60;
T_m = 1/f_m;

% Scaling!!
S_L = (2 * r_max) / H_data; % Length scale factor
S_T = T_m / T_data; % Time scale factor (if S_T < 1 then model runs faster than reality)

% Model Wave Parameters
H_m = S_L * H_data; % Model wave height
A_m = H_m / 2; % Model Amplitude
omega_m = 2*pi/T_m; % Model angular frequency

% Time Vectors
t_data = linspace(0,6*T_data,1000); %Changing the x in (x*T_data) will give more periods
t_m = linspace(0,6*T_m,1000);

% Generate Wave Signals
y_data = A_data * cos(omega_data * t_data); % Real wave 
y_m = A_m * cos(omega_m * t_m); % Scaled model wave 

figure
subplot(2,1,1)
plot(t_data,y_data)
xlabel('Time (s)')
ylabel('Displacement (m)')
title('Date Wave Motion (Buoy 45007)')
grid on

subplot(2,1,2)
plot(t_m,y_m)
xlabel('Time (s)')
ylabel('Displacement')
title('Scaled Slider-Crank Emulated Wave Motion')
grid on

% Display the Key Results!
disp(['Data Wave Height (m): ', num2str(H_data)])
disp(['Data Wave Period (s): ',num2str(T_data)])

disp(['Model Height (m): ',num2str(H_m)])
disp(['Model Crank Radius (m): ',num2str(A_m)])
disp(['Model RPM: ',num2str(T_m)])

%% Calculate Potential Power output from the Waves (Real)
% Physical Constants
rho = 1000;  % kg/m^3 (water density)
g = 9.81;    % m/s^2  (gravity)

E_data = (1/8)*(rho)*(g)*(H_data^2); % Wave energy per unit area

disp(['Lake Superior Wave Energy (J/m^2): ',num2str(E_data)])

% Plot Significant wave height over time
figure
plot(timeUTC, WVHT,'.')
xlabel('Time (Local)')
ylabel('Significant Wave Height (m)')
title('Lake Superior Significant Wave Height - 2025')

