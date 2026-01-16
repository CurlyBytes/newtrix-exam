FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY ["src/Netwrix.DevOps.Test.Api/Netwrix.DevOps.Test.Api.csproj", "src/Netwrix.DevOps.Test.Api/"]
RUN dotnet restore "src/Netwrix.DevOps.Test.Api/Netwrix.DevOps.Test.Api.csproj"
COPY . .
WORKDIR "/src/src/Netwrix.DevOps.Test.Api"
RUN dotnet build "Netwrix.DevOps.Test.Api.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "Netwrix.DevOps.Test.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Netwrix.DevOps.Test.Api.dll"]
