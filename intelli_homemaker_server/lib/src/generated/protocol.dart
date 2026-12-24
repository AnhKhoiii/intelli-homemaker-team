/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:intelli_homemaker_server/src/generated/app_user.dart'
    as _ifdf3km9;
import 'package:intelli_homemaker_server/src/generated/assistant/assistant_conversation_summary.dart'
    as _ig7kagqi;
import 'package:intelli_homemaker_server/src/generated/category.dart'
    as _ipqjuy63;
import 'package:intelli_homemaker_server/src/generated/family_group.dart'
    as _i3powr5x;
import 'package:intelli_homemaker_server/src/generated/family_group_app_user.dart'
    as _il8l8kqd;
import 'package:intelli_homemaker_server/src/generated/family_task.dart'
    as _in30pp4x;
import 'package:intelli_homemaker_server/src/generated/food_item.dart'
    as _i75wpk44;
import 'package:intelli_homemaker_server/src/generated/fridge_change/fridge_change_input.dart'
    as _ivxej8kz;
import 'package:intelli_homemaker_server/src/generated/fridge_food_monthly_stat.dart'
    as _ik8tle4g;
import 'package:intelli_homemaker_server/src/generated/fridge_Item.dart'
    as _iopgzxz2;
import 'package:intelli_homemaker_server/src/generated/meal_plan_entry.dart'
    as _iex3noqm;
import 'package:intelli_homemaker_server/src/generated/meal_recipe.dart'
    as _ivpng59x;
import 'package:intelli_homemaker_server/src/generated/measuring_unit.dart'
    as _iimgs5v6;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'ai_consent.dart' as _iu2d20uv;
import 'app_user.dart' as _i2j2xfrn;
import 'assistant/ai_recipient.dart' as _is43byyd;
import 'assistant/ai_recipient_kind.dart' as _izeac5yf;
import 'assistant/assistant_action.dart' as _in2ghwd9;
import 'assistant/assistant_action_type.dart' as _io7nk5kh;
import 'assistant/assistant_chat_message.dart' as _iqvgdphr;
import 'assistant/assistant_consent_view.dart' as _iejyy9vl;
import 'assistant/assistant_conversation.dart' as _ikd6xdrt;
import 'assistant/assistant_conversation_message.dart' as _iuvpphb6;
import 'assistant/assistant_conversation_summary.dart' as _idbqptm8;
import 'assistant/assistant_conversation_view.dart' as _i4osyuaz;
import 'assistant/assistant_error_code.dart' as _iku4lw6b;
import 'assistant/assistant_exception.dart' as _ixtf2j4x;
import 'assistant/assistant_quota.dart' as _it37gk1h;
import 'assistant/assistant_reply.dart' as _i585l71o;
import 'assistant/assistant_role.dart' as _i03wxav7;
import 'assistant/assistant_settings.dart' as _ivjm7c6m;
import 'assistant/assistant_settings_view.dart' as _inwh5fbi;
import 'assistant/meal_dish_ref.dart' as _in8b4xe9;
import 'assistant/meal_suggestion.dart' as _if2zbaus;
import 'assistant/recipe_draft_proposal.dart' as _i5tcm7tl;
import 'assistant_daily_usage.dart' as _iusxy8ri;
import 'category.dart' as _issw2w8j;
import 'category_food_item.dart' as _ihd4mbt2;
import 'family_group.dart' as _i7t9z3g1;
import 'family_group_app_user.dart' as _iivfykzx;
import 'family_task.dart' as _iqf3em2w;
import 'food_item.dart' as _iqti4kgg;
import 'food_item_instance.dart' as _intjia2q;
import 'fridge_change/fridge_change_error_code.dart' as _i4c0touh;
import 'fridge_change/fridge_change_exception.dart' as _iugzwky4;
import 'fridge_change/fridge_change_input.dart' as _ih3277zv;
import 'fridge_change/fridge_change_issue.dart' as _i40av3jl;
import 'fridge_change/fridge_change_kind.dart' as _i1nj7lq4;
import 'fridge_change/fridge_change_line.dart' as _i2ngz05y;
import 'fridge_change/fridge_change_line_indexes.dart' as _iwwqy32h;
import 'fridge_change/fridge_change_proposal.dart' as _i8qym8uq;
import 'fridge_change/fridge_change_result.dart' as _im5qq4cv;
import 'fridge_change/fridge_chat_apply.dart' as _ijghdomf;
import 'fridge_change/fridge_stock_option.dart' as _izvzl16q;
import 'fridge_food_monthly_stat.dart' as _i9t4qv5h;
import 'fridge_Item.dart' as _i9vgydk0;
import 'fridge_stat_entry.dart' as _ien4nokt;
import 'fridge_transaction.dart' as _ix7hnkha;
import 'meal_plan_change/meal_plan_change.dart' as _iejopa60;
import 'meal_plan_change/meal_plan_change_error_code.dart' as _iabfhohr;
import 'meal_plan_change/meal_plan_change_exception.dart' as _itk6lvw7;
import 'meal_plan_change/meal_plan_change_result.dart' as _iduy61pc;
import 'meal_plan_entry.dart' as _iecttyo8;
import 'meal_recipe.dart' as _i4hta2am;
import 'meal_recipe_bookmark.dart' as _ijuwyk0r;
import 'meal_recipe_step.dart' as _i19tcbi3;
import 'measuring_unit.dart' as _ildps4zx;
import 'scheduled_notify_instance.dart' as _i17kiril;
export 'ai_consent.dart';
export 'app_user.dart';
export 'assistant/ai_recipient.dart';
export 'assistant/ai_recipient_kind.dart';
export 'assistant/assistant_action.dart';
export 'assistant/assistant_action_type.dart';
export 'assistant/assistant_chat_message.dart';
export 'assistant/assistant_consent_view.dart';
export 'assistant/assistant_conversation.dart';
export 'assistant/assistant_conversation_message.dart';
export 'assistant/assistant_conversation_summary.dart';
export 'assistant/assistant_conversation_view.dart';
export 'assistant/assistant_error_code.dart';
export 'assistant/assistant_exception.dart';
export 'assistant/assistant_quota.dart';
export 'assistant/assistant_reply.dart';
export 'assistant/assistant_role.dart';
export 'assistant/assistant_settings.dart';
export 'assistant/assistant_settings_view.dart';
export 'assistant/meal_dish_ref.dart';
export 'assistant/meal_suggestion.dart';
export 'assistant/recipe_draft_proposal.dart';
export 'assistant_daily_usage.dart';
export 'category.dart';
export 'category_food_item.dart';
export 'family_group.dart';
export 'family_group_app_user.dart';
export 'family_task.dart';
export 'food_item.dart';
export 'food_item_instance.dart';
export 'fridge_Item.dart';
export 'fridge_change/fridge_change_error_code.dart';
export 'fridge_change/fridge_change_exception.dart';
export 'fridge_change/fridge_change_input.dart';
export 'fridge_change/fridge_change_issue.dart';
export 'fridge_change/fridge_change_kind.dart';
export 'fridge_change/fridge_change_line.dart';
export 'fridge_change/fridge_change_line_indexes.dart';
export 'fridge_change/fridge_change_proposal.dart';
export 'fridge_change/fridge_change_result.dart';
export 'fridge_change/fridge_chat_apply.dart';
export 'fridge_change/fridge_stock_option.dart';
export 'fridge_food_monthly_stat.dart';
export 'fridge_stat_entry.dart';
export 'fridge_transaction.dart';
export 'meal_plan_change/meal_plan_change.dart';
export 'meal_plan_change/meal_plan_change_error_code.dart';
export 'meal_plan_change/meal_plan_change_exception.dart';
export 'meal_plan_change/meal_plan_change_result.dart';
export 'meal_plan_entry.dart';
export 'meal_recipe.dart';
export 'meal_recipe_bookmark.dart';
export 'meal_recipe_step.dart';
export 'measuring_unit.dart';
export 'scheduled_notify_instance.dart';

class Protocol extends _is.DatabaseSerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    _isp.TableDefinition(
      name: 'ai_consent',
      dartName: 'AiConsent',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'version',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'consentedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'revokedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'recipientId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'gemini\'',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'ai_consent_fk_0',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ai_consent_app_user_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'appUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'app_user',
      dartName: 'AppUser',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'app_user_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'app_user_auth_user_id_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_conversation',
      dartName: 'AssistantConversation',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'familyGroupId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'assistant_conversation_fk_0',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'assistant_conversation_fk_1',
          columns: ['familyGroupId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_conversation_user_updated_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'appUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'updatedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'assistant_conversation_updated_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'updatedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_conversation_message',
      dartName: 'AssistantConversationMessage',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'conversationId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AssistantRole',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'suggestions',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:MealSuggestion>',
        ),
        _isp.ColumnDefinition(
          name: 'allergyApplied',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'assistant_conversation_message_fk_0',
          columns: ['conversationId'],
          referenceTable: 'assistant_conversation',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_conversation_message_conv_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'conversationId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_daily_usage',
      dartName: 'AssistantDailyUsage',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'usageDate',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'count',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'assistant_daily_usage_fk_0',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_daily_usage_user_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'appUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'usageDate',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_settings',
      dartName: 'AssistantSettings',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'allowUnsavedMealPlan',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'assistant_settings_fk_0',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_settings_app_user_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'appUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'category',
      dartName: 'Category',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'category_food_item',
      dartName: 'CategoryFoodItem',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'categoryId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'foodItemId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'category_food_item_fk_0',
          columns: ['categoryId'],
          referenceTable: 'category',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'category_food_item_fk_1',
          columns: ['foodItemId'],
          referenceTable: 'food_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'family_group',
      dartName: 'FamilyGroup',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'createById',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'family_group_fk_0',
          columns: ['createById'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'family_group_app_user',
      dartName: 'FamilyGroupAppUser',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'familyGroupId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'family_group_app_user_fk_0',
          columns: ['familyGroupId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'family_group_app_user_fk_1',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'family_task',
      dartName: 'FamilyTask',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'scheduledNotifyInstanceId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'items',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:FoodItemInstance>',
        ),
        _isp.ColumnDefinition(
          name: 'familyGroupId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'assignedToId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createById',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'unitName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'dueDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'family_task_fk_0',
          columns: ['scheduledNotifyInstanceId'],
          referenceTable: 'scheduled_notify_instance',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'family_task_fk_1',
          columns: ['familyGroupId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'family_task_fk_2',
          columns: ['assignedToId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'family_task_fk_3',
          columns: ['createById'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'food_item',
      dartName: 'FoodItem',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'fridge_chat_apply',
      dartName: 'FridgeChatApply',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'familyId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'addedCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'deductedCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'removedCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'updatedCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_chat_apply_fk_0',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_chat_apply_fk_1',
          columns: ['familyId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'fridge_item',
      dartName: 'FridgeItem',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'familyId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'foodItemId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'measuringUnitId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'expiry',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_item_fk_0',
          columns: ['familyId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_item_fk_1',
          columns: ['foodItemId'],
          referenceTable: 'food_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_item_fk_2',
          columns: ['measuringUnitId'],
          referenceTable: 'measuring_unit',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'fridge_transaction',
      dartName: 'FridgeTransaction',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'familyId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'foodItemId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'measuringUnitId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'quantityChange',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_transaction_fk_0',
          columns: ['familyId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_transaction_fk_1',
          columns: ['foodItemId'],
          referenceTable: 'food_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'fridge_transaction_fk_2',
          columns: ['measuringUnitId'],
          referenceTable: 'measuring_unit',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'meal_plan_entry',
      dartName: 'MealPlanEntry',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'familyGroupId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'meals',
          columnType: _isp.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:MealRecipe>?',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'scheduledAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'meal_plan_entry_fk_0',
          columns: ['familyGroupId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'meal_recipe',
      dartName: 'MealRecipe',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'mealType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'dinner\'',
        ),
        _isp.ColumnDefinition(
          name: 'prepTimeMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
          columnDefault: '30',
        ),
        _isp.ColumnDefinition(
          name: 'servings',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
          columnDefault: '2',
        ),
        _isp.ColumnDefinition(
          name: 'creatorId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'familyGroupId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'isPublic',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'ingredients',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:FoodItemInstance>',
        ),
        _isp.ColumnDefinition(
          name: 'step',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:MealRecipeStep>',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'meal_recipe_fk_0',
          columns: ['creatorId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'meal_recipe_fk_1',
          columns: ['familyGroupId'],
          referenceTable: 'family_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'meal_recipe_is_public_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'isPublic',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'meal_recipe_bookmark',
      dartName: 'MealRecipeBookmark',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'recipeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'appUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'meal_recipe_bookmark_fk_0',
          columns: ['recipeId'],
          referenceTable: 'meal_recipe',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'meal_recipe_bookmark_fk_1',
          columns: ['appUserId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'meal_recipe_bookmark_user_recipe_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'appUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'recipeId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'measuring_unit',
      dartName: 'MeasuringUnit',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'baseUnitId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'scaleFactor',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'measuring_unit_fk_0',
          columns: ['baseUnitId'],
          referenceTable: 'measuring_unit',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'scheduled_notify_instance',
      dartName: 'ScheduledNotifyInstance',
      schema: 'public',
      module: 'intelli_homemaker',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'targetId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'scheduledAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'scheduled_notify_instance_fk_0',
          columns: ['targetId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    ..._iais.Protocol.targetTableDefinitions,
    ..._iacs.Protocol.targetTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iu2d20uv.AiConsent) {
      return _iu2d20uv.AiConsent.fromJson(data) as T;
    }
    if (t == _i2j2xfrn.AppUser) {
      return _i2j2xfrn.AppUser.fromJson(data) as T;
    }
    if (t == _is43byyd.AiRecipient) {
      return _is43byyd.AiRecipient.fromJson(data) as T;
    }
    if (t == _izeac5yf.AiRecipientKind) {
      return _izeac5yf.AiRecipientKind.fromJson(data) as T;
    }
    if (t == _in2ghwd9.AssistantAction) {
      return _in2ghwd9.AssistantAction.fromJson(data) as T;
    }
    if (t == _io7nk5kh.AssistantActionType) {
      return _io7nk5kh.AssistantActionType.fromJson(data) as T;
    }
    if (t == _iqvgdphr.AssistantChatMessage) {
      return _iqvgdphr.AssistantChatMessage.fromJson(data) as T;
    }
    if (t == _iejyy9vl.AssistantConsentView) {
      return _iejyy9vl.AssistantConsentView.fromJson(data) as T;
    }
    if (t == _ikd6xdrt.AssistantConversation) {
      return _ikd6xdrt.AssistantConversation.fromJson(data) as T;
    }
    if (t == _iuvpphb6.AssistantConversationMessage) {
      return _iuvpphb6.AssistantConversationMessage.fromJson(data) as T;
    }
    if (t == _idbqptm8.AssistantConversationSummary) {
      return _idbqptm8.AssistantConversationSummary.fromJson(data) as T;
    }
    if (t == _i4osyuaz.AssistantConversationView) {
      return _i4osyuaz.AssistantConversationView.fromJson(data) as T;
    }
    if (t == _iku4lw6b.AssistantErrorCode) {
      return _iku4lw6b.AssistantErrorCode.fromJson(data) as T;
    }
    if (t == _ixtf2j4x.AssistantException) {
      return _ixtf2j4x.AssistantException.fromJson(data) as T;
    }
    if (t == _it37gk1h.AssistantQuota) {
      return _it37gk1h.AssistantQuota.fromJson(data) as T;
    }
    if (t == _i585l71o.AssistantReply) {
      return _i585l71o.AssistantReply.fromJson(data) as T;
    }
    if (t == _i03wxav7.AssistantRole) {
      return _i03wxav7.AssistantRole.fromJson(data) as T;
    }
    if (t == _ivjm7c6m.AssistantSettings) {
      return _ivjm7c6m.AssistantSettings.fromJson(data) as T;
    }
    if (t == _inwh5fbi.AssistantSettingsView) {
      return _inwh5fbi.AssistantSettingsView.fromJson(data) as T;
    }
    if (t == _in8b4xe9.MealDishRef) {
      return _in8b4xe9.MealDishRef.fromJson(data) as T;
    }
    if (t == _if2zbaus.MealSuggestion) {
      return _if2zbaus.MealSuggestion.fromJson(data) as T;
    }
    if (t == _i5tcm7tl.RecipeDraftProposal) {
      return _i5tcm7tl.RecipeDraftProposal.fromJson(data) as T;
    }
    if (t == _iusxy8ri.AssistantDailyUsage) {
      return _iusxy8ri.AssistantDailyUsage.fromJson(data) as T;
    }
    if (t == _issw2w8j.Category) {
      return _issw2w8j.Category.fromJson(data) as T;
    }
    if (t == _ihd4mbt2.CategoryFoodItem) {
      return _ihd4mbt2.CategoryFoodItem.fromJson(data) as T;
    }
    if (t == _i7t9z3g1.FamilyGroup) {
      return _i7t9z3g1.FamilyGroup.fromJson(data) as T;
    }
    if (t == _iivfykzx.FamilyGroupAppUser) {
      return _iivfykzx.FamilyGroupAppUser.fromJson(data) as T;
    }
    if (t == _iqf3em2w.FamilyTask) {
      return _iqf3em2w.FamilyTask.fromJson(data) as T;
    }
    if (t == _iqti4kgg.FoodItem) {
      return _iqti4kgg.FoodItem.fromJson(data) as T;
    }
    if (t == _intjia2q.FoodItemInstance) {
      return _intjia2q.FoodItemInstance.fromJson(data) as T;
    }
    if (t == _i9vgydk0.FridgeItem) {
      return _i9vgydk0.FridgeItem.fromJson(data) as T;
    }
    if (t == _i4c0touh.FridgeChangeErrorCode) {
      return _i4c0touh.FridgeChangeErrorCode.fromJson(data) as T;
    }
    if (t == _iugzwky4.FridgeChangeException) {
      return _iugzwky4.FridgeChangeException.fromJson(data) as T;
    }
    if (t == _ih3277zv.FridgeChangeInput) {
      return _ih3277zv.FridgeChangeInput.fromJson(data) as T;
    }
    if (t == _i40av3jl.FridgeChangeIssue) {
      return _i40av3jl.FridgeChangeIssue.fromJson(data) as T;
    }
    if (t == _i1nj7lq4.FridgeChangeKind) {
      return _i1nj7lq4.FridgeChangeKind.fromJson(data) as T;
    }
    if (t == _i2ngz05y.FridgeChangeLine) {
      return _i2ngz05y.FridgeChangeLine.fromJson(data) as T;
    }
    if (t == _iwwqy32h.FridgeChangeLineIndexes) {
      return _iwwqy32h.FridgeChangeLineIndexes.fromJson(data) as T;
    }
    if (t == _i8qym8uq.FridgeChangeProposal) {
      return _i8qym8uq.FridgeChangeProposal.fromJson(data) as T;
    }
    if (t == _im5qq4cv.FridgeChangeResult) {
      return _im5qq4cv.FridgeChangeResult.fromJson(data) as T;
    }
    if (t == _ijghdomf.FridgeChatApply) {
      return _ijghdomf.FridgeChatApply.fromJson(data) as T;
    }
    if (t == _izvzl16q.FridgeStockOption) {
      return _izvzl16q.FridgeStockOption.fromJson(data) as T;
    }
    if (t == _i9t4qv5h.FridgeFoodMonthlyStat) {
      return _i9t4qv5h.FridgeFoodMonthlyStat.fromJson(data) as T;
    }
    if (t == _ien4nokt.FridgeStatEntry) {
      return _ien4nokt.FridgeStatEntry.fromJson(data) as T;
    }
    if (t == _ix7hnkha.FridgeTransaction) {
      return _ix7hnkha.FridgeTransaction.fromJson(data) as T;
    }
    if (t == _iejopa60.MealPlanChange) {
      return _iejopa60.MealPlanChange.fromJson(data) as T;
    }
    if (t == _iabfhohr.MealPlanChangeErrorCode) {
      return _iabfhohr.MealPlanChangeErrorCode.fromJson(data) as T;
    }
    if (t == _itk6lvw7.MealPlanChangeException) {
      return _itk6lvw7.MealPlanChangeException.fromJson(data) as T;
    }
    if (t == _iduy61pc.MealPlanChangeResult) {
      return _iduy61pc.MealPlanChangeResult.fromJson(data) as T;
    }
    if (t == _iecttyo8.MealPlanEntry) {
      return _iecttyo8.MealPlanEntry.fromJson(data) as T;
    }
    if (t == _i4hta2am.MealRecipe) {
      return _i4hta2am.MealRecipe.fromJson(data) as T;
    }
    if (t == _ijuwyk0r.MealRecipeBookmark) {
      return _ijuwyk0r.MealRecipeBookmark.fromJson(data) as T;
    }
    if (t == _i19tcbi3.MealRecipeStep) {
      return _i19tcbi3.MealRecipeStep.fromJson(data) as T;
    }
    if (t == _ildps4zx.MeasuringUnit) {
      return _ildps4zx.MeasuringUnit.fromJson(data) as T;
    }
    if (t == _i17kiril.ScheduledNotifyInstance) {
      return _i17kiril.ScheduledNotifyInstance.fromJson(data) as T;
    }
    if (t == _is.getType<_iu2d20uv.AiConsent?>()) {
      return (data != null ? _iu2d20uv.AiConsent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2j2xfrn.AppUser?>()) {
      return (data != null ? _i2j2xfrn.AppUser.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_is43byyd.AiRecipient?>()) {
      return (data != null ? _is43byyd.AiRecipient.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izeac5yf.AiRecipientKind?>()) {
      return (data != null ? _izeac5yf.AiRecipientKind.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_in2ghwd9.AssistantAction?>()) {
      return (data != null ? _in2ghwd9.AssistantAction.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_io7nk5kh.AssistantActionType?>()) {
      return (data != null
              ? _io7nk5kh.AssistantActionType.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iqvgdphr.AssistantChatMessage?>()) {
      return (data != null
              ? _iqvgdphr.AssistantChatMessage.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iejyy9vl.AssistantConsentView?>()) {
      return (data != null
              ? _iejyy9vl.AssistantConsentView.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ikd6xdrt.AssistantConversation?>()) {
      return (data != null
              ? _ikd6xdrt.AssistantConversation.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iuvpphb6.AssistantConversationMessage?>()) {
      return (data != null
              ? _iuvpphb6.AssistantConversationMessage.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_idbqptm8.AssistantConversationSummary?>()) {
      return (data != null
              ? _idbqptm8.AssistantConversationSummary.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i4osyuaz.AssistantConversationView?>()) {
      return (data != null
              ? _i4osyuaz.AssistantConversationView.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iku4lw6b.AssistantErrorCode?>()) {
      return (data != null ? _iku4lw6b.AssistantErrorCode.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixtf2j4x.AssistantException?>()) {
      return (data != null ? _ixtf2j4x.AssistantException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_it37gk1h.AssistantQuota?>()) {
      return (data != null ? _it37gk1h.AssistantQuota.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i585l71o.AssistantReply?>()) {
      return (data != null ? _i585l71o.AssistantReply.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i03wxav7.AssistantRole?>()) {
      return (data != null ? _i03wxav7.AssistantRole.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivjm7c6m.AssistantSettings?>()) {
      return (data != null ? _ivjm7c6m.AssistantSettings.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inwh5fbi.AssistantSettingsView?>()) {
      return (data != null
              ? _inwh5fbi.AssistantSettingsView.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_in8b4xe9.MealDishRef?>()) {
      return (data != null ? _in8b4xe9.MealDishRef.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_if2zbaus.MealSuggestion?>()) {
      return (data != null ? _if2zbaus.MealSuggestion.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i5tcm7tl.RecipeDraftProposal?>()) {
      return (data != null
              ? _i5tcm7tl.RecipeDraftProposal.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iusxy8ri.AssistantDailyUsage?>()) {
      return (data != null
              ? _iusxy8ri.AssistantDailyUsage.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_issw2w8j.Category?>()) {
      return (data != null ? _issw2w8j.Category.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihd4mbt2.CategoryFoodItem?>()) {
      return (data != null ? _ihd4mbt2.CategoryFoodItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7t9z3g1.FamilyGroup?>()) {
      return (data != null ? _i7t9z3g1.FamilyGroup.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iivfykzx.FamilyGroupAppUser?>()) {
      return (data != null ? _iivfykzx.FamilyGroupAppUser.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iqf3em2w.FamilyTask?>()) {
      return (data != null ? _iqf3em2w.FamilyTask.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iqti4kgg.FoodItem?>()) {
      return (data != null ? _iqti4kgg.FoodItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_intjia2q.FoodItemInstance?>()) {
      return (data != null ? _intjia2q.FoodItemInstance.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9vgydk0.FridgeItem?>()) {
      return (data != null ? _i9vgydk0.FridgeItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4c0touh.FridgeChangeErrorCode?>()) {
      return (data != null
              ? _i4c0touh.FridgeChangeErrorCode.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iugzwky4.FridgeChangeException?>()) {
      return (data != null
              ? _iugzwky4.FridgeChangeException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ih3277zv.FridgeChangeInput?>()) {
      return (data != null ? _ih3277zv.FridgeChangeInput.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i40av3jl.FridgeChangeIssue?>()) {
      return (data != null ? _i40av3jl.FridgeChangeIssue.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i1nj7lq4.FridgeChangeKind?>()) {
      return (data != null ? _i1nj7lq4.FridgeChangeKind.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i2ngz05y.FridgeChangeLine?>()) {
      return (data != null ? _i2ngz05y.FridgeChangeLine.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwwqy32h.FridgeChangeLineIndexes?>()) {
      return (data != null
              ? _iwwqy32h.FridgeChangeLineIndexes.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i8qym8uq.FridgeChangeProposal?>()) {
      return (data != null
              ? _i8qym8uq.FridgeChangeProposal.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_im5qq4cv.FridgeChangeResult?>()) {
      return (data != null ? _im5qq4cv.FridgeChangeResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijghdomf.FridgeChatApply?>()) {
      return (data != null ? _ijghdomf.FridgeChatApply.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izvzl16q.FridgeStockOption?>()) {
      return (data != null ? _izvzl16q.FridgeStockOption.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9t4qv5h.FridgeFoodMonthlyStat?>()) {
      return (data != null
              ? _i9t4qv5h.FridgeFoodMonthlyStat.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ien4nokt.FridgeStatEntry?>()) {
      return (data != null ? _ien4nokt.FridgeStatEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ix7hnkha.FridgeTransaction?>()) {
      return (data != null ? _ix7hnkha.FridgeTransaction.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iejopa60.MealPlanChange?>()) {
      return (data != null ? _iejopa60.MealPlanChange.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iabfhohr.MealPlanChangeErrorCode?>()) {
      return (data != null
              ? _iabfhohr.MealPlanChangeErrorCode.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_itk6lvw7.MealPlanChangeException?>()) {
      return (data != null
              ? _itk6lvw7.MealPlanChangeException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iduy61pc.MealPlanChangeResult?>()) {
      return (data != null
              ? _iduy61pc.MealPlanChangeResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iecttyo8.MealPlanEntry?>()) {
      return (data != null ? _iecttyo8.MealPlanEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4hta2am.MealRecipe?>()) {
      return (data != null ? _i4hta2am.MealRecipe.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijuwyk0r.MealRecipeBookmark?>()) {
      return (data != null ? _ijuwyk0r.MealRecipeBookmark.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i19tcbi3.MealRecipeStep?>()) {
      return (data != null ? _i19tcbi3.MealRecipeStep.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ildps4zx.MeasuringUnit?>()) {
      return (data != null ? _ildps4zx.MeasuringUnit.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i17kiril.ScheduledNotifyInstance?>()) {
      return (data != null
              ? _i17kiril.ScheduledNotifyInstance.fromJson(data)
              : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_if2zbaus.MealSuggestion>) {
      return (data as List)
              .map((e) => deserialize<_if2zbaus.MealSuggestion>(e))
              .toList()
          as T;
    }
    if (t == List<_iuvpphb6.AssistantConversationMessage>) {
      return (data as List)
              .map(
                (e) => deserialize<_iuvpphb6.AssistantConversationMessage>(e),
              )
              .toList()
          as T;
    }
    if (t == List<_in2ghwd9.AssistantAction>) {
      return (data as List)
              .map((e) => deserialize<_in2ghwd9.AssistantAction>(e))
              .toList()
          as T;
    }
    if (t == List<_intjia2q.FoodItemInstance>) {
      return (data as List)
              .map((e) => deserialize<_intjia2q.FoodItemInstance>(e))
              .toList()
          as T;
    }
    if (t == List<_izvzl16q.FridgeStockOption>) {
      return (data as List)
              .map((e) => deserialize<_izvzl16q.FridgeStockOption>(e))
              .toList()
          as T;
    }
    if (t == List<_i40av3jl.FridgeChangeIssue>) {
      return (data as List)
              .map((e) => deserialize<_i40av3jl.FridgeChangeIssue>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i2ngz05y.FridgeChangeLine>) {
      return (data as List)
              .map((e) => deserialize<_i2ngz05y.FridgeChangeLine>(e))
              .toList()
          as T;
    }
    if (t == List<_ien4nokt.FridgeStatEntry>) {
      return (data as List)
              .map((e) => deserialize<_ien4nokt.FridgeStatEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i4hta2am.MealRecipe>) {
      return (data as List)
              .map((e) => deserialize<_i4hta2am.MealRecipe>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_i4hta2am.MealRecipe>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i4hta2am.MealRecipe>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i19tcbi3.MealRecipeStep>) {
      return (data as List)
              .map((e) => deserialize<_i19tcbi3.MealRecipeStep>(e))
              .toList()
          as T;
    }
    if (t == List<_ig7kagqi.AssistantConversationSummary>) {
      return (data as List)
              .map(
                (e) => deserialize<_ig7kagqi.AssistantConversationSummary>(e),
              )
              .toList()
          as T;
    }
    if (t == List<_is.UuidValue>) {
      return (data as List).map((e) => deserialize<_is.UuidValue>(e)).toList()
          as T;
    }
    if (t == _is.getType<List<_is.UuidValue>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_is.UuidValue>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i3powr5x.FamilyGroup>) {
      return (data as List)
              .map((e) => deserialize<_i3powr5x.FamilyGroup>(e))
              .toList()
          as T;
    }
    if (t == List<_il8l8kqd.FamilyGroupAppUser>) {
      return (data as List)
              .map((e) => deserialize<_il8l8kqd.FamilyGroupAppUser>(e))
              .toList()
          as T;
    }
    if (t == List<_in30pp4x.FamilyTask>) {
      return (data as List)
              .map((e) => deserialize<_in30pp4x.FamilyTask>(e))
              .toList()
          as T;
    }
    if (t == List<_iopgzxz2.FridgeItem>) {
      return (data as List)
              .map((e) => deserialize<_iopgzxz2.FridgeItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ivxej8kz.FridgeChangeInput>) {
      return (data as List)
              .map((e) => deserialize<_ivxej8kz.FridgeChangeInput>(e))
              .toList()
          as T;
    }
    if (t == List<_ik8tle4g.FridgeFoodMonthlyStat>) {
      return (data as List)
              .map((e) => deserialize<_ik8tle4g.FridgeFoodMonthlyStat>(e))
              .toList()
          as T;
    }
    if (t == List<_iex3noqm.MealPlanEntry>) {
      return (data as List)
              .map((e) => deserialize<_iex3noqm.MealPlanEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_ivpng59x.MealRecipe>) {
      return (data as List)
              .map((e) => deserialize<_ivpng59x.MealRecipe>(e))
              .toList()
          as T;
    }
    if (t == List<_ifdf3km9.AppUser>) {
      return (data as List)
              .map((e) => deserialize<_ifdf3km9.AppUser>(e))
              .toList()
          as T;
    }
    if (t == List<_ipqjuy63.Category>) {
      return (data as List)
              .map((e) => deserialize<_ipqjuy63.Category>(e))
              .toList()
          as T;
    }
    if (t == List<_i75wpk44.FoodItem>) {
      return (data as List)
              .map((e) => deserialize<_i75wpk44.FoodItem>(e))
              .toList()
          as T;
    }
    if (t == List<_iimgs5v6.MeasuringUnit>) {
      return (data as List)
              .map((e) => deserialize<_iimgs5v6.MeasuringUnit>(e))
              .toList()
          as T;
    }
    try {
      return _iais.Protocol().deserialize<T>(data, t);
    } on _is.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _iacs.Protocol().deserialize<T>(data, t);
    } on _is.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _isp.Protocol().deserialize<T>(data, t);
    } on _is.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iu2d20uv.AiConsent => 'AiConsent',
      _i2j2xfrn.AppUser => 'AppUser',
      _is43byyd.AiRecipient => 'AiRecipient',
      _izeac5yf.AiRecipientKind => 'AiRecipientKind',
      _in2ghwd9.AssistantAction => 'AssistantAction',
      _io7nk5kh.AssistantActionType => 'AssistantActionType',
      _iqvgdphr.AssistantChatMessage => 'AssistantChatMessage',
      _iejyy9vl.AssistantConsentView => 'AssistantConsentView',
      _ikd6xdrt.AssistantConversation => 'AssistantConversation',
      _iuvpphb6.AssistantConversationMessage => 'AssistantConversationMessage',
      _idbqptm8.AssistantConversationSummary => 'AssistantConversationSummary',
      _i4osyuaz.AssistantConversationView => 'AssistantConversationView',
      _iku4lw6b.AssistantErrorCode => 'AssistantErrorCode',
      _ixtf2j4x.AssistantException => 'AssistantException',
      _it37gk1h.AssistantQuota => 'AssistantQuota',
      _i585l71o.AssistantReply => 'AssistantReply',
      _i03wxav7.AssistantRole => 'AssistantRole',
      _ivjm7c6m.AssistantSettings => 'AssistantSettings',
      _inwh5fbi.AssistantSettingsView => 'AssistantSettingsView',
      _in8b4xe9.MealDishRef => 'MealDishRef',
      _if2zbaus.MealSuggestion => 'MealSuggestion',
      _i5tcm7tl.RecipeDraftProposal => 'RecipeDraftProposal',
      _iusxy8ri.AssistantDailyUsage => 'AssistantDailyUsage',
      _issw2w8j.Category => 'Category',
      _ihd4mbt2.CategoryFoodItem => 'CategoryFoodItem',
      _i7t9z3g1.FamilyGroup => 'FamilyGroup',
      _iivfykzx.FamilyGroupAppUser => 'FamilyGroupAppUser',
      _iqf3em2w.FamilyTask => 'FamilyTask',
      _iqti4kgg.FoodItem => 'FoodItem',
      _intjia2q.FoodItemInstance => 'FoodItemInstance',
      _i9vgydk0.FridgeItem => 'FridgeItem',
      _i4c0touh.FridgeChangeErrorCode => 'FridgeChangeErrorCode',
      _iugzwky4.FridgeChangeException => 'FridgeChangeException',
      _ih3277zv.FridgeChangeInput => 'FridgeChangeInput',
      _i40av3jl.FridgeChangeIssue => 'FridgeChangeIssue',
      _i1nj7lq4.FridgeChangeKind => 'FridgeChangeKind',
      _i2ngz05y.FridgeChangeLine => 'FridgeChangeLine',
      _iwwqy32h.FridgeChangeLineIndexes => 'FridgeChangeLineIndexes',
      _i8qym8uq.FridgeChangeProposal => 'FridgeChangeProposal',
      _im5qq4cv.FridgeChangeResult => 'FridgeChangeResult',
      _ijghdomf.FridgeChatApply => 'FridgeChatApply',
      _izvzl16q.FridgeStockOption => 'FridgeStockOption',
      _i9t4qv5h.FridgeFoodMonthlyStat => 'FridgeFoodMonthlyStat',
      _ien4nokt.FridgeStatEntry => 'FridgeStatEntry',
      _ix7hnkha.FridgeTransaction => 'FridgeTransaction',
      _iejopa60.MealPlanChange => 'MealPlanChange',
      _iabfhohr.MealPlanChangeErrorCode => 'MealPlanChangeErrorCode',
      _itk6lvw7.MealPlanChangeException => 'MealPlanChangeException',
      _iduy61pc.MealPlanChangeResult => 'MealPlanChangeResult',
      _iecttyo8.MealPlanEntry => 'MealPlanEntry',
      _i4hta2am.MealRecipe => 'MealRecipe',
      _ijuwyk0r.MealRecipeBookmark => 'MealRecipeBookmark',
      _i19tcbi3.MealRecipeStep => 'MealRecipeStep',
      _ildps4zx.MeasuringUnit => 'MeasuringUnit',
      _i17kiril.ScheduledNotifyInstance => 'ScheduledNotifyInstance',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'intelli_homemaker.',
        '',
      );
    }

    switch (data) {
      case _iu2d20uv.AiConsent():
        return 'AiConsent';
      case _i2j2xfrn.AppUser():
        return 'AppUser';
      case _is43byyd.AiRecipient():
        return 'AiRecipient';
      case _izeac5yf.AiRecipientKind():
        return 'AiRecipientKind';
      case _in2ghwd9.AssistantAction():
        return 'AssistantAction';
      case _io7nk5kh.AssistantActionType():
        return 'AssistantActionType';
      case _iqvgdphr.AssistantChatMessage():
        return 'AssistantChatMessage';
      case _iejyy9vl.AssistantConsentView():
        return 'AssistantConsentView';
      case _ikd6xdrt.AssistantConversation():
        return 'AssistantConversation';
      case _iuvpphb6.AssistantConversationMessage():
        return 'AssistantConversationMessage';
      case _idbqptm8.AssistantConversationSummary():
        return 'AssistantConversationSummary';
      case _i4osyuaz.AssistantConversationView():
        return 'AssistantConversationView';
      case _iku4lw6b.AssistantErrorCode():
        return 'AssistantErrorCode';
      case _ixtf2j4x.AssistantException():
        return 'AssistantException';
      case _it37gk1h.AssistantQuota():
        return 'AssistantQuota';
      case _i585l71o.AssistantReply():
        return 'AssistantReply';
      case _i03wxav7.AssistantRole():
        return 'AssistantRole';
      case _ivjm7c6m.AssistantSettings():
        return 'AssistantSettings';
      case _inwh5fbi.AssistantSettingsView():
        return 'AssistantSettingsView';
      case _in8b4xe9.MealDishRef():
        return 'MealDishRef';
      case _if2zbaus.MealSuggestion():
        return 'MealSuggestion';
      case _i5tcm7tl.RecipeDraftProposal():
        return 'RecipeDraftProposal';
      case _iusxy8ri.AssistantDailyUsage():
        return 'AssistantDailyUsage';
      case _issw2w8j.Category():
        return 'Category';
      case _ihd4mbt2.CategoryFoodItem():
        return 'CategoryFoodItem';
      case _i7t9z3g1.FamilyGroup():
        return 'FamilyGroup';
      case _iivfykzx.FamilyGroupAppUser():
        return 'FamilyGroupAppUser';
      case _iqf3em2w.FamilyTask():
        return 'FamilyTask';
      case _iqti4kgg.FoodItem():
        return 'FoodItem';
      case _intjia2q.FoodItemInstance():
        return 'FoodItemInstance';
      case _i9vgydk0.FridgeItem():
        return 'FridgeItem';
      case _i4c0touh.FridgeChangeErrorCode():
        return 'FridgeChangeErrorCode';
      case _iugzwky4.FridgeChangeException():
        return 'FridgeChangeException';
      case _ih3277zv.FridgeChangeInput():
        return 'FridgeChangeInput';
      case _i40av3jl.FridgeChangeIssue():
        return 'FridgeChangeIssue';
      case _i1nj7lq4.FridgeChangeKind():
        return 'FridgeChangeKind';
      case _i2ngz05y.FridgeChangeLine():
        return 'FridgeChangeLine';
      case _iwwqy32h.FridgeChangeLineIndexes():
        return 'FridgeChangeLineIndexes';
      case _i8qym8uq.FridgeChangeProposal():
        return 'FridgeChangeProposal';
      case _im5qq4cv.FridgeChangeResult():
        return 'FridgeChangeResult';
      case _ijghdomf.FridgeChatApply():
        return 'FridgeChatApply';
      case _izvzl16q.FridgeStockOption():
        return 'FridgeStockOption';
      case _i9t4qv5h.FridgeFoodMonthlyStat():
        return 'FridgeFoodMonthlyStat';
      case _ien4nokt.FridgeStatEntry():
        return 'FridgeStatEntry';
      case _ix7hnkha.FridgeTransaction():
        return 'FridgeTransaction';
      case _iejopa60.MealPlanChange():
        return 'MealPlanChange';
      case _iabfhohr.MealPlanChangeErrorCode():
        return 'MealPlanChangeErrorCode';
      case _itk6lvw7.MealPlanChangeException():
        return 'MealPlanChangeException';
      case _iduy61pc.MealPlanChangeResult():
        return 'MealPlanChangeResult';
      case _iecttyo8.MealPlanEntry():
        return 'MealPlanEntry';
      case _i4hta2am.MealRecipe():
        return 'MealRecipe';
      case _ijuwyk0r.MealRecipeBookmark():
        return 'MealRecipeBookmark';
      case _i19tcbi3.MealRecipeStep():
        return 'MealRecipeStep';
      case _ildps4zx.MeasuringUnit():
        return 'MeasuringUnit';
      case _i17kiril.ScheduledNotifyInstance():
        return 'ScheduledNotifyInstance';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AiConsent') {
      return deserialize<_iu2d20uv.AiConsent>(data['data']);
    }
    if (dataClassName == 'AppUser') {
      return deserialize<_i2j2xfrn.AppUser>(data['data']);
    }
    if (dataClassName == 'AiRecipient') {
      return deserialize<_is43byyd.AiRecipient>(data['data']);
    }
    if (dataClassName == 'AiRecipientKind') {
      return deserialize<_izeac5yf.AiRecipientKind>(data['data']);
    }
    if (dataClassName == 'AssistantAction') {
      return deserialize<_in2ghwd9.AssistantAction>(data['data']);
    }
    if (dataClassName == 'AssistantActionType') {
      return deserialize<_io7nk5kh.AssistantActionType>(data['data']);
    }
    if (dataClassName == 'AssistantChatMessage') {
      return deserialize<_iqvgdphr.AssistantChatMessage>(data['data']);
    }
    if (dataClassName == 'AssistantConsentView') {
      return deserialize<_iejyy9vl.AssistantConsentView>(data['data']);
    }
    if (dataClassName == 'AssistantConversation') {
      return deserialize<_ikd6xdrt.AssistantConversation>(data['data']);
    }
    if (dataClassName == 'AssistantConversationMessage') {
      return deserialize<_iuvpphb6.AssistantConversationMessage>(data['data']);
    }
    if (dataClassName == 'AssistantConversationSummary') {
      return deserialize<_idbqptm8.AssistantConversationSummary>(data['data']);
    }
    if (dataClassName == 'AssistantConversationView') {
      return deserialize<_i4osyuaz.AssistantConversationView>(data['data']);
    }
    if (dataClassName == 'AssistantErrorCode') {
      return deserialize<_iku4lw6b.AssistantErrorCode>(data['data']);
    }
    if (dataClassName == 'AssistantException') {
      return deserialize<_ixtf2j4x.AssistantException>(data['data']);
    }
    if (dataClassName == 'AssistantQuota') {
      return deserialize<_it37gk1h.AssistantQuota>(data['data']);
    }
    if (dataClassName == 'AssistantReply') {
      return deserialize<_i585l71o.AssistantReply>(data['data']);
    }
    if (dataClassName == 'AssistantRole') {
      return deserialize<_i03wxav7.AssistantRole>(data['data']);
    }
    if (dataClassName == 'AssistantSettings') {
      return deserialize<_ivjm7c6m.AssistantSettings>(data['data']);
    }
    if (dataClassName == 'AssistantSettingsView') {
      return deserialize<_inwh5fbi.AssistantSettingsView>(data['data']);
    }
    if (dataClassName == 'MealDishRef') {
      return deserialize<_in8b4xe9.MealDishRef>(data['data']);
    }
    if (dataClassName == 'MealSuggestion') {
      return deserialize<_if2zbaus.MealSuggestion>(data['data']);
    }
    if (dataClassName == 'RecipeDraftProposal') {
      return deserialize<_i5tcm7tl.RecipeDraftProposal>(data['data']);
    }
    if (dataClassName == 'AssistantDailyUsage') {
      return deserialize<_iusxy8ri.AssistantDailyUsage>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_issw2w8j.Category>(data['data']);
    }
    if (dataClassName == 'CategoryFoodItem') {
      return deserialize<_ihd4mbt2.CategoryFoodItem>(data['data']);
    }
    if (dataClassName == 'FamilyGroup') {
      return deserialize<_i7t9z3g1.FamilyGroup>(data['data']);
    }
    if (dataClassName == 'FamilyGroupAppUser') {
      return deserialize<_iivfykzx.FamilyGroupAppUser>(data['data']);
    }
    if (dataClassName == 'FamilyTask') {
      return deserialize<_iqf3em2w.FamilyTask>(data['data']);
    }
    if (dataClassName == 'FoodItem') {
      return deserialize<_iqti4kgg.FoodItem>(data['data']);
    }
    if (dataClassName == 'FoodItemInstance') {
      return deserialize<_intjia2q.FoodItemInstance>(data['data']);
    }
    if (dataClassName == 'FridgeItem') {
      return deserialize<_i9vgydk0.FridgeItem>(data['data']);
    }
    if (dataClassName == 'FridgeChangeErrorCode') {
      return deserialize<_i4c0touh.FridgeChangeErrorCode>(data['data']);
    }
    if (dataClassName == 'FridgeChangeException') {
      return deserialize<_iugzwky4.FridgeChangeException>(data['data']);
    }
    if (dataClassName == 'FridgeChangeInput') {
      return deserialize<_ih3277zv.FridgeChangeInput>(data['data']);
    }
    if (dataClassName == 'FridgeChangeIssue') {
      return deserialize<_i40av3jl.FridgeChangeIssue>(data['data']);
    }
    if (dataClassName == 'FridgeChangeKind') {
      return deserialize<_i1nj7lq4.FridgeChangeKind>(data['data']);
    }
    if (dataClassName == 'FridgeChangeLine') {
      return deserialize<_i2ngz05y.FridgeChangeLine>(data['data']);
    }
    if (dataClassName == 'FridgeChangeLineIndexes') {
      return deserialize<_iwwqy32h.FridgeChangeLineIndexes>(data['data']);
    }
    if (dataClassName == 'FridgeChangeProposal') {
      return deserialize<_i8qym8uq.FridgeChangeProposal>(data['data']);
    }
    if (dataClassName == 'FridgeChangeResult') {
      return deserialize<_im5qq4cv.FridgeChangeResult>(data['data']);
    }
    if (dataClassName == 'FridgeChatApply') {
      return deserialize<_ijghdomf.FridgeChatApply>(data['data']);
    }
    if (dataClassName == 'FridgeStockOption') {
      return deserialize<_izvzl16q.FridgeStockOption>(data['data']);
    }
    if (dataClassName == 'FridgeFoodMonthlyStat') {
      return deserialize<_i9t4qv5h.FridgeFoodMonthlyStat>(data['data']);
    }
    if (dataClassName == 'FridgeStatEntry') {
      return deserialize<_ien4nokt.FridgeStatEntry>(data['data']);
    }
    if (dataClassName == 'FridgeTransaction') {
      return deserialize<_ix7hnkha.FridgeTransaction>(data['data']);
    }
    if (dataClassName == 'MealPlanChange') {
      return deserialize<_iejopa60.MealPlanChange>(data['data']);
    }
    if (dataClassName == 'MealPlanChangeErrorCode') {
      return deserialize<_iabfhohr.MealPlanChangeErrorCode>(data['data']);
    }
    if (dataClassName == 'MealPlanChangeException') {
      return deserialize<_itk6lvw7.MealPlanChangeException>(data['data']);
    }
    if (dataClassName == 'MealPlanChangeResult') {
      return deserialize<_iduy61pc.MealPlanChangeResult>(data['data']);
    }
    if (dataClassName == 'MealPlanEntry') {
      return deserialize<_iecttyo8.MealPlanEntry>(data['data']);
    }
    if (dataClassName == 'MealRecipe') {
      return deserialize<_i4hta2am.MealRecipe>(data['data']);
    }
    if (dataClassName == 'MealRecipeBookmark') {
      return deserialize<_ijuwyk0r.MealRecipeBookmark>(data['data']);
    }
    if (dataClassName == 'MealRecipeStep') {
      return deserialize<_i19tcbi3.MealRecipeStep>(data['data']);
    }
    if (dataClassName == 'MeasuringUnit') {
      return deserialize<_ildps4zx.MeasuringUnit>(data['data']);
    }
    if (dataClassName == 'ScheduledNotifyInstance') {
      return deserialize<_i17kiril.ScheduledNotifyInstance>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _iais.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _iacs.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _isp.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('intelli_homemaker', this);
    _iacs.Protocol().registerHostProtocol('intelli_homemaker', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iu2d20uv.AiConsent:
        return _iu2d20uv.AiConsent.t;
      case _i2j2xfrn.AppUser:
        return _i2j2xfrn.AppUser.t;
      case _ikd6xdrt.AssistantConversation:
        return _ikd6xdrt.AssistantConversation.t;
      case _iuvpphb6.AssistantConversationMessage:
        return _iuvpphb6.AssistantConversationMessage.t;
      case _ivjm7c6m.AssistantSettings:
        return _ivjm7c6m.AssistantSettings.t;
      case _iusxy8ri.AssistantDailyUsage:
        return _iusxy8ri.AssistantDailyUsage.t;
      case _issw2w8j.Category:
        return _issw2w8j.Category.t;
      case _ihd4mbt2.CategoryFoodItem:
        return _ihd4mbt2.CategoryFoodItem.t;
      case _i7t9z3g1.FamilyGroup:
        return _i7t9z3g1.FamilyGroup.t;
      case _iivfykzx.FamilyGroupAppUser:
        return _iivfykzx.FamilyGroupAppUser.t;
      case _iqf3em2w.FamilyTask:
        return _iqf3em2w.FamilyTask.t;
      case _iqti4kgg.FoodItem:
        return _iqti4kgg.FoodItem.t;
      case _i9vgydk0.FridgeItem:
        return _i9vgydk0.FridgeItem.t;
      case _ijghdomf.FridgeChatApply:
        return _ijghdomf.FridgeChatApply.t;
      case _ix7hnkha.FridgeTransaction:
        return _ix7hnkha.FridgeTransaction.t;
      case _iecttyo8.MealPlanEntry:
        return _iecttyo8.MealPlanEntry.t;
      case _i4hta2am.MealRecipe:
        return _i4hta2am.MealRecipe.t;
      case _ijuwyk0r.MealRecipeBookmark:
        return _ijuwyk0r.MealRecipeBookmark.t;
      case _ildps4zx.MeasuringUnit:
        return _ildps4zx.MeasuringUnit.t;
      case _i17kiril.ScheduledNotifyInstance:
        return _i17kiril.ScheduledNotifyInstance.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'intelli_homemaker';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
