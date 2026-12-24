import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';

/// Hai khuôn JSON của câu trả lời. Tên loại đề xuất lấy từ sổ đăng ký, nên
/// thêm một loại vào sổ là khuôn tự nhận nó.
///
/// Không đặt `maxItems` trong schema: Gemini Interactions API mở rộng các giới
/// hạn độ dài mảng lồng nhau thành quá nhiều trạng thái (HTTP 400). Server tự
/// giới hạn độ dài mọi mảng khi đọc JSON.
class AssistantResponseSchema {
  AssistantResponseSchema(this._actions);

  final AssistantActionRegistry _actions;

  Map<String, Object?> _baseProperties() => {
    'text': {'type': 'string'},
    'allergyApplied': {'type': 'boolean'},
    'suggestions': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'ref': {
            'type': ['string', 'null'],
          },
          'name': {'type': 'string'},
          'reason': {'type': 'string'},
          'useSoon': _stringList,
          'have': _stringList,
          'missing': _stringList,
        },
        'required': ['ref', 'name', 'reason', 'useSoon', 'have', 'missing'],
      },
    },
    'fridgeChanges': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'kind': {
            'type': 'string',
            'enum': ['add', 'deduct', 'update', 'delete'],
          },
          'ref': {
            'type': ['string', 'null'],
          },
          'name': {'type': 'string'},
          'quantity': {
            'type': ['number', 'null'],
          },
          'unit': {
            'type': ['string', 'null'],
          },
          'expiry': {
            'type': ['string', 'null'],
          },
        },
        'required': ['kind', 'ref', 'name', 'quantity', 'unit', 'expiry'],
      },
    },
    'cookedRecipeRef': {
      'type': ['string', 'null'],
    },
    'actions': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'type': {
            'type': 'string',
            'enum': _actions.typeNames,
          },
          'ref': {
            'type': ['string', 'null'],
          },
          'targetRef': {
            'type': ['string', 'null'],
          },
          'targetDish': {
            'type': ['string', 'null'],
          },
          'name': {'type': 'string'},
          'title': {
            'type': ['string', 'null'],
          },
          'description': {
            'type': ['string', 'null'],
          },
          'missing': _stringList,
          'date': {'type': 'string'},
          'mealType': {'type': 'string'},
          'isCompleted': {
            'type': ['boolean', 'null'],
          },
          'recipeDraft': {
            'type': ['object', 'null'],
            'properties': {
              'name': {'type': 'string'},
              'description': {
                'type': ['string', 'null'],
              },
              'mealType': {
                'type': ['string', 'null'],
              },
              'prepTimeMinutes': {
                'type': ['integer', 'null'],
              },
              'servings': {
                'type': ['integer', 'null'],
              },
              'ingredients': {
                'type': 'array',
                'items': {
                  'type': 'object',
                  'properties': {
                    'name': {'type': 'string'},
                    'quantity': {
                      'type': ['number', 'null'],
                    },
                    'unit': {
                      'type': ['string', 'null'],
                    },
                  },
                  'required': ['name', 'quantity', 'unit'],
                },
              },
              'steps': {
                'type': 'array',
                'items': {'type': 'string'},
              },
            },
            'required': [
              'name',
              'description',
              'mealType',
              'prepTimeMinutes',
              'servings',
              'ingredients',
              'steps',
            ],
          },
        },
        'required': [
          'type',
          'ref',
          'targetRef',
          'targetDish',
          'name',
          'title',
          'description',
          'missing',
          'date',
          'mealType',
          'isCompleted',
          'recipeDraft',
        ],
      },
    },
  };

  static const List<String> _baseRequired = [
    'text',
    'allergyApplied',
    'suggestions',
    'fridgeChanges',
    'cookedRecipeRef',
    'actions',
  ];

  /// Khuôn JSON lượt 1: cho phép yêu cầu đọc thêm ngữ cảnh qua `fetchContext`.
  Map<String, Object?> get withFetch => {
    'type': 'object',
    'properties': {
      ..._baseProperties(),
      'fetchContext': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'kind': {
              'type': 'string',
              'enum': [
                'fullFridge',
                'mealPlanRange',
                'allTasks',
                'monthlyStats',
              ],
            },
            'fromDate': {
              'type': ['string', 'null'],
            },
            'toDate': {
              'type': ['string', 'null'],
            },
            'includeCompleted': {
              'type': ['boolean', 'null'],
            },
            'year': {
              'type': ['integer', 'null'],
            },
            'month': {
              'type': ['integer', 'null'],
            },
          },
          'required': [
            'kind',
            'fromDate',
            'toDate',
            'includeCompleted',
            'year',
            'month',
          ],
        },
      },
    },
    'required': [..._baseRequired, 'fetchContext'],
  };

  /// Khuôn JSON lượt cuối (không có `fetchContext`). Độ dài do server tự kiểm tra.
  Map<String, Object?> get finalRound => {
    'type': 'object',
    'properties': _baseProperties(),
    'required': _baseRequired,
  };

  static const Map<String, Object?> _stringList = {
    'type': 'array',
    'items': {'type': 'string'},
  };
}
