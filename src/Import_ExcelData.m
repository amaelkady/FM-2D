function PROPERTY=import_ExcelData(FrameType,ExcelFilePath,ExcelFileName,NStory,NBay,FloorLink,MFconnection,GFX,Units)
% Public compatibility entry point; the GUI uses the app-private reader.
% Resolve the selected workbook by its full path without changing folders.
PROPERTY=read_Excel_BuildingData(FrameType,ExcelFilePath,ExcelFileName,NStory,NBay,FloorLink,MFconnection,GFX,Units);
end
