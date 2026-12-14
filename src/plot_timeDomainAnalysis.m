% FUNCTION plot_timeDomainAnalysis(s,fs,sType)
% PURPOSE:
%   This function plots the time-domain representation of a given signal.
%
% INPUTS:
%   1)     s, a vector of size (N x 1), where N is the number of elements
%             s represents the signal to analyze
%             REQUIRED INPUT TO FUNCTION
%   2)    fs, a scalar
%             fs is the sampling frequency that signal s was generated with
%             REQUIRED INPUT TO FUNCTION
%   3) sType, a string that describes the signal s
%             OPTIONAL INPUT TO FUNCTION
% OUTPUTS:
%   none (generates 1 plot)
%
% EXAMPLE CALLS TO FUNCTION...
%   1) plot_timeDomainAnalysis(s,fs)
%   2) plot_timeDomainAnalysis(s,fs,"Vibrato")
%
function plot_timeDomainAnalysis(s,fs,sType)
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %                 Time Domain Representation of Signal                %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    N    = length(s);
    Ts   = 1/fs;
    Tmax = (N-1)*Ts;
    t    = 0:Ts:Tmax;

    figure;
    plot(t, s);
    xlabel('Time [s]');
    ylabel('Signal Amplitude');
    if exist("sType","var")
        title(strcat("Time Domain Representation of "+sType+" Signal"));
    else
        title("Time Domain Representation of Signal");
    end
end