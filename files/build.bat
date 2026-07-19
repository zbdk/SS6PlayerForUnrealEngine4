setlocal
set MSBUILD=C:\Program Files\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\amd64\MSBuild.exe
set SLN_FILE=%~dp0..\Ss6PlayerExamples\Ss6PlayerExamples.sln

"%MSBUILD%" %SLN_FILE% /p:Configuration="Development Editor" /p:Platform=Win64 > %~dp0out.log || exit /b 1
"%MSBUILD%" %SLN_FILE% /p:Configuration="Development" /p:Platform=Win64 > %~dp0out.log || exit /b 1
echo Build Success!
exit /b 0
