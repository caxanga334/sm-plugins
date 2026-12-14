#include <sourcemod>
#include <sdkhooks>
#include <sdktools>

#pragma newdecls required
#pragma semicolon 1

public Plugin myinfo =
{
	name = "Entcreate",
	author = "caxanga334",
	description = "Allow admins to spawn entities using an ent_create style command.",
	version = "1.0.0",
	url = "https://github.com/caxanga334/navbot-plugins"
};


public void OnPluginStart()
{
	RegAdminCmd("sm_entcreate", Command_EntCreate, ADMFLAG_CHEATS, "Creates entities.");
}

Action Command_EntCreate(int client, int args)
{
	if (client == 0)
	{
		ReplyToCommand(client, "This command cannot be used from the server console!");
		return Plugin_Handled;
	}

	if (args < 1)
	{
		ReplyToCommand(client, "[SM] Usage: sm_entcreate <entity classname> <key 1> <value 1> ... <key N> <value N>");
		ReplyToCommand(client, "Key value pairs are optional.");
		return Plugin_Handled;
	}

	char classname[128];
	GetCmdArg(1, classname, sizeof(classname));

	int entity = CreateEntityByName(classname);

	if (entity == INVALID_ENT_REFERENCE)
	{
		ReplyToCommand(client, "[SM] Error: Entity of classname \"%s\" does not exist!", classname);
		return Plugin_Handled;
	}

	char key[512];
	char value[2048];

	for (int i = 2; i <= args; i += 2)
	{
		int i2 = i + 1;

		if (i2 > args) { break; }

		GetCmdArg(i, key, sizeof(key));
		GetCmdArg(i2, value, sizeof(value));

		DispatchKeyValue(entity, key, value);
	}


	float pos[3];
	GetEntitySpawnPosition(client, pos);
	TeleportEntity(entity, pos, NULL_VECTOR, NULL_VECTOR);
	DispatchSpawn(entity);
	ActivateEntity(entity);

	ReplyToCommand(client, "[SM] Spawned entity.");
	return Plugin_Handled;
}

bool TraceFilter(int entity, int contentsMask, any data)
{
	// Ignore entities with m_hActiveWeapon. Includes players and NPCs
	if (HasEntProp(entity, Prop_Data, "m_hActiveWeapon"))
	{
		return false;
	}

	// hit everything else
	return true;
}

void GetEntitySpawnPosition(int client, float pos[3], float offset = 2.0)
{
	float eyeAngles[3];
	float eyePos[3];
	float endPos[3];
	float fwd[3];
	GetClientEyeAngles(client, eyeAngles);
	GetClientEyePosition(client, eyePos);
	GetAngleVectors(eyeAngles, fwd, NULL_VECTOR, NULL_VECTOR);
	endPos[0] = eyePos[0] + (fwd[0] * 16384.0);
	endPos[1] = eyePos[1] + (fwd[1] * 16384.0);
	endPos[2] = eyePos[2] + (fwd[2] * 16384.0);
	TR_TraceRayFilter(eyePos, endPos, MASK_SOLID, RayType_EndPoint, TraceFilter);
	TR_GetEndPosition(pos);
	pos[2] += offset;
}