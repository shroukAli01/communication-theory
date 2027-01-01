function save_png(f, fileName, widthIn, heightIn)
% SAVE_PNG Saves figure f as a 150-dpi PNG of the given size in inches.
    set(f, 'PaperUnits','inches', 'PaperPosition',[0 0 widthIn heightIn]);
    print(f, fileName, '-dpng', '-r150');
end
